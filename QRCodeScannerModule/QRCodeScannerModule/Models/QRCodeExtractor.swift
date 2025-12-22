//
//  QRCodeExtractor.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import UIKit
import Vision
import PDFKit

enum QRCodeExtractor {
  static func extractQRCode(from image: UIImage, completion: @escaping (String?) -> Void) {
    guard let cgImage = image.cgImage else {
      completion(nil)
      return
    }
    
    let request = VNDetectBarcodesRequest { request, error in
      guard error == nil,
            let results = request.results as? [VNBarcodeObservation],
            let payload = results.first?.payloadStringValue else {
        completion(nil)
        return
      }
      completion(payload)
    }
    
    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    DispatchQueue.global(qos: .userInitiated).async {
      do {
        try handler.perform([request])
      } catch {
        completion(nil)
      }
    }
  }
  
  static func extractQRCode(from pdfURL: URL) async -> String? {
    guard let pdfDocument = PDFDocument(url: pdfURL) else { return nil }
    
    for pageIndex in 0..<pdfDocument.pageCount {
      guard let page = pdfDocument.page(at: pageIndex) else { continue }
      let pageImage = page.thumbnail(of: CGSize(width: 1000, height: 1000), for: .mediaBox)
      
      if let code = await withCheckedContinuation({ continuation in
        extractQRCode(from: pageImage) { result in
          continuation.resume(returning: result)
        }
      }) {
        return code
      }
    }
    return nil
  }
}
