//
//  ZoomableScrollView.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI

struct ZoomableScrollView<Content: View>: UIViewRepresentable {
  let content: Content
  let onZoomEnd: (() -> Void)?
  
  init(onZoomEnd: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
    self.content = content()
    self.onZoomEnd = onZoomEnd
  }
  
  func makeCoordinator() -> Coordinator {
    Coordinator(onZoomEnd: onZoomEnd)
  }
  
  func makeUIView(context: Context) -> UIScrollView {
    let scrollView = UIScrollView()
    scrollView.minimumZoomScale = 1.0
    scrollView.maximumZoomScale = 4.0
    scrollView.delegate = context.coordinator
    
    let hostingController = UIHostingController(rootView: content)
    context.coordinator.hostingController = hostingController
    
    hostingController.loadViewIfNeeded()
    
    if let hostedView = hostingController.view {
      hostedView.translatesAutoresizingMaskIntoConstraints = true
      hostedView.frame = scrollView.bounds
      hostedView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      scrollView.addSubview(hostedView)
    }
    return scrollView
  }
  
  func updateUIView(_ uiView: UIScrollView, context: Context) {
    context.coordinator.hostingController?.rootView = content
  }
  
  class Coordinator: NSObject, UIScrollViewDelegate {
    var hostingController: UIHostingController<Content>?
    private let onZoomEnd: (() -> Void)?
    private var zoomEndWorkItem: DispatchWorkItem?
    
    init(onZoomEnd: (() -> Void)?) {
      self.onZoomEnd = onZoomEnd
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
      return hostingController?.view
    }
    
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
      zoomEndWorkItem?.cancel()
      
      let workItem = DispatchWorkItem { [weak self] in
        self?.onZoomEnd?()
      }
      zoomEndWorkItem = workItem
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
    }
  }
}
