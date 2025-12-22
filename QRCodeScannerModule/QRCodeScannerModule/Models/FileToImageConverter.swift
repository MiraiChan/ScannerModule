//
//  FileToImageConverter.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import UIKit
import PDFKit

enum FileToImageConverter {
  enum FileConversionResult {
    case singleImage(UIImage)
    case multipleImages([UIImage])
    case failure
  }
  
  static func convertToImages(from url: URL) -> FileConversionResult {
    let fileExtension = url.pathExtension.lowercased()
    
    switch fileExtension {
    case "pdf":
      let images = renderAllPagesOfPDF(from: url)
      guard !images.isEmpty else {
        return .failure
      }
      if images.count == 1, let firstImage = images.first {
        return .singleImage(firstImage)
      } else {
        return .multipleImages(images)
      }
    case "png", "jpg", "jpeg", "heic":
      if let image = UIImage(contentsOfFile: url.path) {
        return .singleImage(image)
      }
      return .failure
    default:
      return .failure
    }
  }
  
  private static func renderAllPagesOfPDF(from url: URL) -> [UIImage] {
    guard let document = PDFDocument(url: url) else { return [] }
    
    var images: [UIImage] = []
    
    for pageIndex in 0..<document.pageCount {
      guard let page = document.page(at: pageIndex) else { continue }
      
      let pageRect = page.bounds(for: .mediaBox)
      let scale: CGFloat = 3.0
      let scaledSize = CGSize(width: pageRect.width * scale, height: pageRect.height * scale)
      
      UIGraphicsBeginImageContextWithOptions(scaledSize, true, 0.0)
      guard let context = UIGraphicsGetCurrentContext() else { continue }
      
      context.saveGState()
      context.translateBy(x: 0, y: scaledSize.height)
      context.scaleBy(x: 1.0, y: -1.0)
      context.scaleBy(x: scale, y: scale)
      page.draw(with: .mediaBox, to: context)
      context.restoreGState()
      
      if let image = UIGraphicsGetImageFromCurrentImageContext() {
        images.append(image)
      }
      UIGraphicsEndImageContext()
    }
    return images
  }
}
