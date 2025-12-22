//
//  CameraView.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI
import AVKit

struct CameraView: UIViewRepresentable {
  var frameSize: CGSize
  var session: AVCaptureSession
  
  func makeUIView(context: Context) -> UIView {
    let view = UIView(frame: CGRect(origin: .zero, size: frameSize))
    let previewLayer = AVCaptureVideoPreviewLayer(session: session)
    previewLayer.videoGravity = .resizeAspectFill
    previewLayer.frame = view.bounds
    view.layer.addSublayer(previewLayer)
    
    Logger.console.info("AVCaptureVideoPreviewLayer added")
    
    return view
  }
  
  func updateUIView(_ uiView: UIView, context: Context) {
    DispatchQueue.main.async {
      if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
        previewLayer.session = session
        previewLayer.frame = uiView.bounds
        Logger.console.info("CameraView updated with frame: \(uiView.bounds)")
        Logger.console.info("CameraView updated")
      }
    }
  }
}
