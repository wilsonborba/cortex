import Foundation
import AVFoundation
#if os(macOS)
import Cocoa
import FlutterMacOS
#else
import UIKit
import Flutter
#endif

/// Same foreground-only contract as Android. Captures stay in the app's private
/// cache, never a user folder; cancelling/backgrounding removes only this clip.
final class CortexAppleBridge: NSObject, FlutterStreamHandler {
  private var sink: FlutterEventSink?
  private var recorder: AVAudioRecorder?
  private var file: URL?
  private var captureID: String?
  private var startedAt: TimeInterval = 0
  private var timer: Timer?
  private var observers: [NSObjectProtocol] = []
  private var permissionPending = false
  private var permissionEpoch = 0
  private let methods: FlutterMethodChannel
  private let levels: FlutterEventChannel
  private let country: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    methods = FlutterMethodChannel(name: "com.asodya.cortex/voice", binaryMessenger: messenger)
    levels = FlutterEventChannel(name: "com.asodya.cortex/voice_levels", binaryMessenger: messenger)
    country = FlutterMethodChannel(name: "com.asodya.cortex/native", binaryMessenger: messenger)
    super.init()
    levels.setStreamHandler(self)
    methods.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { result(FlutterError(code: "disposed", message: "Recorder unavailable", details: nil)); return }
      self.handle(call, result: result)
    }
    country.setMethodCallHandler { call, result in
      guard call.method == "localizedCountryName" else { result(FlutterMethodNotImplemented); return }
      guard let args = call.arguments as? [String: Any], let code = args["countryCode"] as? String,
            !code.trimmingCharacters(in: .whitespaces).isEmpty else {
        result(FlutterError(code: "invalid_country_code", message: "Country code is missing", details: nil)); return
      }
      result(Locale.current.localizedString(forRegionCode: code) ?? code)
    }
    #if os(macOS)
    let background = NSApplication.didResignActiveNotification
    #else
    let background = UIApplication.willResignActiveNotification
    observers.append(NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification,
      object: nil, queue: .main) { [weak self] _ in self?.discard(reason: "interrupted") })
    #endif
    observers.append(NotificationCenter.default.addObserver(forName: background, object: nil, queue: .main) {
      [weak self] _ in self?.discard(reason: "background")
    })
  }

  deinit {
    timer?.invalidate()
    recorder?.stop()
    if let file = file { try? FileManager.default.removeItem(at: file) }
    for observer in observers { NotificationCenter.default.removeObserver(observer) }
  }

  private var foreground: Bool {
    #if os(macOS)
    return NSApplication.shared.isActive
    #else
    return UIApplication.shared.applicationState == .active
    #endif
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "permission":
      guard !permissionPending else { result(error("busy")); return }
      let status = AVCaptureDevice.authorizationStatus(for: .audio)
      if status != .notDetermined {
        result(["granted": status == .authorized, "settings_required": status == .denied || status == .restricted]); return
      }
      permissionPending = true
      permissionEpoch += 1
      let epoch = permissionEpoch
      AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
        DispatchQueue.main.async {
          guard let self = self, self.permissionEpoch == epoch else {
            result(FlutterError(code: "cancelled", message: "Permission request ended", details: nil)); return
          }
          self.permissionPending = false
          result(["granted": granted, "settings_required": !granted])
        }
      }
    case "start":
      guard foreground, recorder == nil, AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
        result(error("capture_unavailable")); return
      }
      do {
        #if !os(macOS)
        try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement)
        try AVAudioSession.sharedInstance().setActive(true)
        #endif
        let id = UUID().uuidString
        let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
          .appendingPathComponent("cortex-voice", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
          attributes: [.posixPermissions: 0o700])
        let url = folder.appendingPathComponent(id + ".m4a")
        file = url
        let audio = try AVAudioRecorder(url: url, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC,
          AVSampleRateKey: 16000, AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 64000])
        recorder = audio
        audio.isMeteringEnabled = true
        guard audio.record(forDuration: 600) else { try? FileManager.default.removeItem(at: url); throw NSError(domain: "CortexVoice", code: 1) }
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
        recorder = audio; file = url; captureID = id
        startedAt = ProcessInfo.processInfo.systemUptime
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in self?.sample() }
        result(["id": id])
      } catch {
        discard(reason: "capture_failed"); result(self.error("capture_failed"))
      }
    case "stop":
      guard let id = args?["id"] as? String, id == captureID, let url = file,
            let audio = recorder else { result(error("not_recording")); return }
      let duration = Int((ProcessInfo.processInfo.systemUptime - startedAt) * 1000)
      audio.stop(); timer?.invalidate(); timer = nil
      do {
        let size = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? NSNumber
        guard let size = size, size.intValue > 0, size.intValue <= 25 * 1024 * 1024,
              duration > 0, duration <= 600000 else { throw NSError(domain: "CortexVoice", code: 2) }
        let bytes = try Data(contentsOf: url)
        discard(reason: nil)
        result(["bytes": FlutterStandardTypedData(bytes: bytes), "name": "voice.m4a",
                "content_type": "audio/mp4", "duration_ms": duration])
      } catch { discard(reason: "capture_failed"); result(self.error("capture_failed")) }
    case "cancel":
      if args?["id"] as? String == captureID { discard(reason: "cancelled") }
      result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func sample() {
    guard let audio = recorder, let id = captureID else { return }
    let elapsed = Int((ProcessInfo.processInfo.systemUptime - startedAt) * 1000)
    guard foreground else { discard(reason: "background"); return }
    if elapsed >= 600000 {
      audio.stop(); timer?.invalidate(); timer = nil
      sink?(["type": "limit", "id": id]); return
    }
    guard audio.isRecording else { discard(reason: "capture_failed"); return }
    audio.updateMeters()
    let amplitude = pow(10, Double(audio.peakPower(forChannel: 0)) / 20) * 32767
    let peak = amplitude.isFinite ? Int(min(32767, max(0, amplitude))) : 0
    sink?(["type": "level", "id": id, "peak": peak, "elapsed_ms": elapsed])
  }

  private func discard(reason: String?) {
    let id = captureID
    timer?.invalidate(); timer = nil
    recorder?.stop(); recorder = nil; captureID = nil
    if let file = file { try? FileManager.default.removeItem(at: file) }
    file = nil
    #if !os(macOS)
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    #endif
    if let reason = reason, let id = id { sink?(["type": "cancelled", "id": id, "reason": reason, "peak": 0, "elapsed_ms": 0]) }
  }

  private func error(_ code: String) -> FlutterError {
    FlutterError(code: code, message: "Voice capture is unavailable", details: nil)
  }
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events; return nil
  }
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    discard(reason: "listener_closed"); sink = nil; return nil
  }
}
