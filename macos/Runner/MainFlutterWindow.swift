import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var nativeBridge: CortexAppleBridge?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    nativeBridge = CortexAppleBridge(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
