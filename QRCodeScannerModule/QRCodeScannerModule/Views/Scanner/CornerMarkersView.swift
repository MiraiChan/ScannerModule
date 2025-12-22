//
//  CornerMarkersView.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI

struct CornerMarkersView: View {
  let scannerState: CameraScannerView.ScannerState
  let isDetectingCode: Bool
  let isScanning: Bool
  
  var body: some View {
    ForEach(0...4, id: \.self) { index in
      let rotation = Double(index) * RotationAngle.defaultAngle
      
      RoundedRectangle(cornerRadius: CornerRadius.ultraTiny, style: .circular)
      // defines the length of the corners
        .trim(from: TrimConstants.cornerTrimStart, to: TrimConstants.cornerTrimEnd)
        .stroke(
          scannerState == .failed ? Color.redError :
            (isDetectingCode || isScanning ? Styles.Surfaces.purpleSecondary : Styles.Colors.bright),
          style: StrokeStyle(
            lineWidth: LineSizes.LineWidth.medium,
            lineCap: .round,
            lineJoin: .round
          )
        )
        .rotationEffect(.init(degrees: rotation))
    }
  }
}
