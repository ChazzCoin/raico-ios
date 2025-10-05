//
//  PartScannerView.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//

import SwiftUI
import AVFoundation
import Vision

struct BarcodeScannerExample: View {
    @State private var scannedCode: String = ""
    @State private var showScanner = false
    @State private var copied = false
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer().padding()
            if scannedCode.isEmpty {
                Text("No barcode scanned")
                    .foregroundColor(.secondary)
            } else {
                HStack {
                    Text("Scanned:")
                        .font(.headline)
                    Text(scannedCode)
                        .font(.headline)
                        .onTapAnimation {
                            UIPasteboard.general.string = scannedCode
                            // Hide feedback after delay
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    copied = false
                                }
                            }
                        }
                }
                
            }
            
            Button("Scan Barcode") {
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
        .fullScreenCover(isPresented: $showScanner) {
//            VsiBarcodeScanner(onRsults: { code in
//                self.scannedCode = code
//                self.showScanner = false
//                
//                // ⚡ Hook: Save to Realm or attach to contact/part/vehicle here
//                print("Scanned barcode: \(code)")
//            }, onClose: {
//                
//            })
        }
    }
}


struct VsiBarcodeScanner: View {
    let onResult: (String) -> Void
    let onClose: () -> Void   // allow parent to dismiss camera
    
    var body: some View {
        ZStack {
            // Camera Preview
            BarcodeScannerView { code in
                self.onResult(code)
            }
            .ignoresSafeArea()
            
            // Overlay UI
            VStack {
                // Top bar
                HStack {
                    // Close Button
                    Button(action: { onClose() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                    }
                    .padding(.leading, 20)
                    
                    Spacer()
                    
                    // Placeholder for Settings
                    Button(action: {
                        // TODO: Add camera settings action
                        print("⚙️ Camera settings tapped")
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                    }
                    .padding(.trailing, 20)
                }
                .padding(.top, 40) // avoid status bar
                
                Spacer()
            }
        }
    }
}


// MARK: - SwiftUI Wrapper
struct BarcodeScannerView: UIViewControllerRepresentable {
    var onBarcodeScanned: (String) -> Void
    
    func makeUIViewController(context: Context) -> ScannerViewController {
        let vc = ScannerViewController()
        vc.onBarcodeScanned = onBarcodeScanned
        return vc
    }
    
    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}
}

class ScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    var onBarcodeScanned: ((String) -> Void)?
    
    private let captureSession = AVCaptureSession()
    private let queue = DispatchQueue(label: "BarcodeScannerQueue")
    private var didFindCode = false
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var overlay: ScannerOverlay!
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer.frame = view.bounds
        
        if let connection = previewLayer.connection,
           connection.isVideoOrientationSupported {
            
            // Map device orientation to AVCaptureVideoOrientation
            switch UIApplication.shared.windows.first?.windowScene?.interfaceOrientation {
            case .portrait: connection.videoOrientation = .portrait
            case .portraitUpsideDown: connection.videoOrientation = .portraitUpsideDown
            case .landscapeLeft: connection.videoOrientation = .landscapeLeft
            case .landscapeRight: connection.videoOrientation = .landscapeRight
            default: connection.videoOrientation = .portrait
            }
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateVideoOrientation),
            name: UIDevice.orientationDidChangeNotification,
            object: nil
        )
        startSession()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: UIDevice.orientationDidChangeNotification, object: nil)
        stopSession()
    }

    @objc private func updateVideoOrientation() {
        guard let connection = previewLayer.connection,
              connection.isVideoOrientationSupported else { return }
        
        switch UIDevice.current.orientation {
            case .portrait: connection.videoOrientation = .portrait
            case .portraitUpsideDown: connection.videoOrientation = .portraitUpsideDown
            case .landscapeLeft: connection.videoOrientation = .landscapeRight // 🤯 note: device vs camera flip
            case .landscapeRight: connection.videoOrientation = .landscapeLeft
            default: break
        }
    }

    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
        setupOverlay()
    }
    
    // MARK: - Camera Setup
    private func setupCamera() {
        guard let videoDevice = AVCaptureDevice.default(for: .video),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice)
        else { return }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: queue)
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.layer.bounds
        view.layer.addSublayer(previewLayer)
    }
    
    private func setupOverlay() {
        overlay = ScannerOverlay(frame: view.bounds)
        overlay.isUserInteractionEnabled = false
        view.addSubview(overlay)
    }
    
    // MARK: - Session Control
    private func startSession() {
        queue.async {
            if !self.captureSession.isRunning {
                self.captureSession.startRunning()
            }
        }
    }
    
    private func stopSession() {
        queue.async {
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }
    }
    
    // MARK: - Barcode Detection
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard !didFindCode,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let request = VNDetectBarcodesRequest { [weak self] request, error in
            guard let self = self else { return }
            if self.didFindCode { return }
            
            if let results = request.results as? [VNBarcodeObservation] {
                for result in results {
                    if let code = result.payloadStringValue {
                        self.didFindCode = true
                        
                        DispatchQueue.main.async {
                            self.overlay.flashBorder()
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            self.onBarcodeScanned?(code)
                        }
                        
                        // Stop session safely after short delay
                        self.queue.asyncAfter(deadline: .now() + 0.3) {
                            self.captureSession.stopRunning()
                            self.stopSession()
                        }
                        return
                    }
                }
            }
        }
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }
}


class ScannerOverlay: UIView {
    private var scanBar: UIView?
    
    private var cutoutRect: CGRect {
        CGRect(
            x: bounds.midX - 150,
            y: bounds.midY - 100,
            width: 300,
            height: 200
        )
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.sublayers?.removeAll() // clear before redraw
        setupMaskAndBorder()
//        bringSubviewToFront(scanBar ?? UIView())
    }
    
    private func setupMaskAndBorder() {
        // Dark overlay
        let path = UIBezierPath(rect: bounds)
        let cutout = UIBezierPath(roundedRect: cutoutRect, cornerRadius: 16).reversing()
        path.append(cutout)
        
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        maskLayer.fillRule = .evenOdd
        maskLayer.fillColor = UIColor.black.withAlphaComponent(0.5).cgColor
        layer.addSublayer(maskLayer)
        
        // Green border
        let border = CAShapeLayer()
        border.path = UIBezierPath(roundedRect: cutoutRect, cornerRadius: 16).cgPath
        border.lineWidth = 2
        border.strokeColor = UIColor.systemGreen.cgColor
        border.fillColor = UIColor.clear.cgColor
        layer.addSublayer(border)
    }
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
//        addScanBar()
    }
    
    private func addScanBar() {
        let barHeight: CGFloat = 4
        let bar = UIView(frame: CGRect(
            x: cutoutRect.minX,
            y: cutoutRect.minY,
            width: cutoutRect.width,
            height: barHeight
        ))
        
        // Red gradient laser
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.red.withAlphaComponent(0.9).cgColor,
            UIColor.red.withAlphaComponent(0.6).cgColor,
            UIColor.red.withAlphaComponent(0.9).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        gradient.frame = bar.bounds
        bar.layer.addSublayer(gradient)
        
        addSubview(bar)
        scanBar = bar
        
        // Animate scan bar
        UIView.animate(withDuration: 2.0,
                       delay: 0,
                       options: [.repeat, .autoreverse, .curveEaseInOut],
                       animations: {
            bar.frame.origin.y = self.cutoutRect.maxY - barHeight
        })
    }
    
    func flashBorder() {
        guard let sublayers = layer.sublayers else { return }
        for layer in sublayers {
            if let shapeLayer = layer as? CAShapeLayer {
                let animation = CABasicAnimation(keyPath: "strokeColor")
                animation.fromValue = UIColor.systemGreen.cgColor
                animation.toValue = UIColor.systemBlue.cgColor
                animation.duration = 0.3
                animation.autoreverses = true
                shapeLayer.add(animation, forKey: "flashColor")
            }
        }
    }
}
