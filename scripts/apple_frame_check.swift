import Foundation
import Vision
import ImageIO

// OCR only the unsigned, signed-out CI fixture; never run on user sessions.
guard CommandLine.arguments.count == 2,
      let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
  fputs("Missing simulator frame\n", stderr); exit(2)
}
let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
try VNImageRequestHandler(cgImage: image).perform([request])
let text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ").lowercased()
guard text.contains("cortex"), text.contains("log in") || text.contains("sign in"),
      !["could not finish", "check your connection", "storage is unavailable", "could not restore"].contains(where: text.contains) else {
  fputs("Actual simulator frame did not show the native Cortex entry\n", stderr); exit(3)
}
print("Native Cortex signed-out entry visibly rendered")
