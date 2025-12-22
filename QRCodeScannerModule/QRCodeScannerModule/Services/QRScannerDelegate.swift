//
//  Untitled.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import SwiftUI
import AVKit

class QRScannerDelegate: NSObject, ObservableObject, AVCaptureMetadataOutputObjectsDelegate {
  @Published var isScanning = false
  
  var onDetectingCodeChanged: ((Bool) -> Void)?
  var onScannedCodeChanged: ((String) -> Void)?
  
  private var lastScannedCode: String?
  
  func metadataOutput(
    _ output: AVCaptureMetadataOutput,
    didOutput metadataObjects: [AVMetadataObject],
    from connection: AVCaptureConnection
  ) {
    Logger.console.info("Metadata received: \(metadataObjects.count) objects")
    if let metaObject = metadataObjects.first {
      guard let readableObject = metaObject as? AVMetadataMachineReadableCodeObject else { return }
      guard let code = readableObject.stringValue else { return }
      
      if code == lastScannedCode {
        return
      }
      
      lastScannedCode = code
      onDetectingCodeChanged?(true)
      isScanning = true
      onScannedCodeChanged?(code)
      Logger.console.info("Code detected: \(code)")
    } else {
      onScannedCodeChanged?("")
      onDetectingCodeChanged?(false)
      isScanning = false
    }
  }
}
