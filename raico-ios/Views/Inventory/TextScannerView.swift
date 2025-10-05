//
//  TextScannerView.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//

import SwiftUI
import AVFoundation
import Vision

struct TextScannerExample: View {
    @State private var scannedText: String = ""
    @State private var showScanner = false
    @State private var copied = false
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            VsiTextFieldWithScanner(
                label: "Scan or Type",
                text: $scannedText,
                minHeight: 44,
                maxHeight: 200
            )
            .padding()
//                .onTapAnimation {
//                    UIPasteboard.general.string = scannedText
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
//                        withAnimation {
//                            copied = false
//                        }
//                    }
//                }
            Button("Scan Text") {
                showScanner = true
            }
            .buttonStyle(.borderedProminent)
            
            Spacer().padding()
        }
        .overlay(alignment: .bottomTrailing) {
            if copied {
                Text("Copied ✅")
                    .font(.caption)
                    .padding(6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(8)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showScanner) {
            VStack {
                Text(scannedText)
                    .font(.body)
                    .padding()
                TextScannerView { text in
                    self.scannedText = text
                    self.showScanner = false
                    print("Scanned text: \(text)")
                }
            }
            
        }
    }
}


struct TextScannerView: UIViewControllerRepresentable {
    var onTextScanned: (String) -> Void
    
    func makeUIViewController(context: Context) -> ScannerTextViewController {
        let vc = ScannerTextViewController()
        vc.onTextScanned = onTextScanned
        return vc
    }
    
    func updateUIViewController(_ uiViewController: ScannerTextViewController, context: Context) {}
}

class ScannerTextViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    var onTextScanned: ((String) -> Void)?
    private let captureSession = AVCaptureSession()
    private let queue = DispatchQueue(label: "TextScannerQueue")
    private var didFindText = false
    
    private var recentMatches: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        guard let videoInput = try? AVCaptureDeviceInput(device: videoCaptureDevice) else { return }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: queue)
        
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.layer.bounds
        view.layer.addSublayer(previewLayer)
        
        // ✅ Start camera on background thread
        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard !didFindText,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        if let device = AVCaptureDevice.default(for: .video) {
            if device.isAdjustingFocus {
                return // skip this frame, camera is still focusing
            }
        }
        
//        let request = VNRecognizeTextRequest { request, error in
//            guard let results = request.results as? [VNRecognizedTextObservation] else { return }
//            
//            
//            let recognizedStrings = results.compactMap {
//                $0.topCandidates(1).first
//            }.filter {
//                $0.confidence > 0.85   // adjust threshold as needed
//            }.map { $0.string }
//            
//            if !recognizedStrings.isEmpty {
//                self.didFindText = true
//                let text = recognizedStrings.joined(separator: " ")
//                DispatchQueue.main.async {
//                    self.onTextScanned?(text)
//                    DispatchQueue.global(qos: .userInitiated).async {
//                        self.captureSession.stopRunning()
//                    }
//                }
//            }
//        }
        let request = VNRecognizeTextRequest { request, error in
            guard let results = request.results as? [VNRecognizedTextObservation] else { return }
            
            let recognizedStrings = results.compactMap {
                $0.topCandidates(1).first
            }.filter {
                $0.confidence > 0.85   // adjust threshold as needed
            }.map { $0.string }
            
            if !recognizedStrings.isEmpty {
                self.didFindText = true
                let text = recognizedStrings.joined(separator: " ")
                
                // ✅ Extract structured fields
                let names = TextExtractor.extractNames(from: text)
                let phones = TextExtractor.extractPhoneNumbers(from: text)
                let emails = TextExtractor.extractEmails(from: text)
                let addresses = TextExtractor.extractAddresses(from: text)
                let postalCodes = TextExtractor.extractPostalCodes(from: text)
                let urls = TextExtractor.extractURLs(from: text)
                
                // ✅ Format nicely into a single string
                var formatted = ""
                if !names.isEmpty     { formatted += "\n\(names.joined(separator: ", "))\n" }
                if !phones.isEmpty    { formatted += "\n\(phones.joined(separator: ", "))\n" }
                if !emails.isEmpty    { formatted += "\n\(emails.joined(separator: ", "))\n" }
                if !addresses.isEmpty { formatted += "\n\(addresses.joined(separator: " | "))\n" }
                if !postalCodes.isEmpty { formatted += "\n\(postalCodes.joined(separator: ", "))\n" }
                if !urls.isEmpty      { formatted += "\n\(urls.joined(separator: ", "))\n" }
                
                // ✅ Deliver back to your SwiftUI/handler
                DispatchQueue.main.async {
                    self.onTextScanned?(formatted.isEmpty ? text : formatted)
                    DispatchQueue.global(qos: .userInitiated).async {
                        self.captureSession.stopRunning()
                    }
                }
            }
        }

        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["en-US"]
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }
}
