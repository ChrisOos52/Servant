import Foundation
import PDFKit
import Vision
import Speech
import AppKit

let args = CommandLine.arguments
if args.count < 3 { exit(1) }
let mode = args.dropFirst().first!
let path = args.dropFirst(2).first!

if mode == "pdf2txt" {
    guard let doc = PDFDocument(url: URL(fileURLWithPath: path)) else { exit(2) }
    var out = ""
    for i in 0..<doc.pageCount {
        guard let p = doc.page(at: i) else { continue }
        let t = (p.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { out += t + "\n\n"; continue }
        let b = p.bounds(for: .mediaBox)
        let sz = CGSize(width: b.width * 2, height: b.height * 2)
        let img = NSImage(size: sz)
        img.lockFocus()
        NSColor.white.set()
        NSRect(origin: .zero, size: sz).fill()
        if let ctx = NSGraphicsContext.current?.cgContext { ctx.scaleBy(x: 2, y: 2); p.draw(with: .mediaBox, to: ctx) }
        img.unlockFocus()
        if let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            let req = VNRecognizeTextRequest()
            req.recognitionLevel = .accurate
            try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
            let ocr = (req.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
            if !ocr.isEmpty { out += ocr + "\n\n" }
        }
    }
    print(out)
} else if mode == "media2txt" {
    let s = DispatchSemaphore(value: 0)
    SFSpeechRecognizer.requestAuthorization { st in
        guard st == .authorized, let r = SFSpeechRecognizer(locale: Locale(identifier: "en-ZA")) ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US")) else { exit(3) }
        let q = SFSpeechURLRecognitionRequest(url: URL(fileURLWithPath: path))
        q.requiresOnDeviceRecognition = true
        r.recognitionTask(with: q) { res, err in
            if let res = res, res.isFinal { print(res.bestTranscription.formattedString); s.signal() }
            else if err != nil { exit(5) }
        }
    }
    s.wait()
}

else if mode == "ocrimg" {
    guard let img = NSImage(contentsOfFile: path), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { exit(4) }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .fast
    try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    print((req.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n"))
}
