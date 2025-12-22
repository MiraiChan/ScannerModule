//
//  DocumentPicker.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI
import UniformTypeIdentifiers

struct DocumentPicker: UIViewControllerRepresentable {
  var completion: (URL) -> Void
  
  func makeCoordinator() -> Coordinator {
    Coordinator(completion: completion)
  }
  
  func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
    let types = [UTType.text, UTType.data, UTType.pdf]
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
    picker.delegate = context.coordinator
    return picker
  }
  
  func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
  
  class Coordinator: NSObject, UIDocumentPickerDelegate {
    var completion: (URL) -> Void
    
    init(completion: @escaping (URL) -> Void) {
      self.completion = completion
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
      guard let url = urls.first else { return }
      completion(url)
    }
  }
}
