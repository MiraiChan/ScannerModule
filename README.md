# ScannerModule

This repository demonstrates the **QR code scanning module** I worked on.  
It shows **what I implemented** in SwiftUI **+ AVFoundation, Vision, and PDFKit** for scanning QR codes from both the camera and files (PDFs or images).

## What I Worked On

- **Real-time camera QR scanning** (`CameraScannerView`, `CameraView`, `ScannerView`)
- **File-to-image conversion** for PDFs and images (`FileToImageConverter`)
- **QR code extraction** from images and PDFs (`QRCodeExtractor`)
- **Zoomable image viewer** (`ZoomableScrollView`)
- **Custom scanner UI**: overlay animations, corner markers (`AnimatedOverlayView`, `CornerMarkersView`, `ScanFilesActionSheet`)
- **Scanner logic** and state management (`ScannerViewModel`, `CameraService`, `QRScannerDelegate`)
- **Document picking** (`DocumentPicker`)

## Tech Stack

- SwiftUI — for building the user interface.

- AVFoundation — for camera access and video capture.

- Vision — for detecting QR codes in images.

- PDFKit — for rendering PDF files into images.

- UIKit — used via UIViewRepresentable for wrapping UIScrollView, UIImagePickerController, and UIDocumentPickerViewController.

## Project Structure

QRScannerModule/<br>
├── Models/<br>
│ ├── FileToImageConverter.swift<br>
│ ├── QRCodeExtractor.swift<br>
│ └── ReportingDataModel.swift<br>
├── Views/<br>
│ ├── Scanner/<br>
│ │ ├── CameraScannerView.swift<br>
│ │ ├── ScannerView.swift<br>
│ │ ├── CameraView.swift<br>
│ │ ├── ZoomableScrollView.swift<br>
│ │ ├── ScanFilesActionSheet.swift<br>
│ │ ├── AnimatedOverlayView.swift<br>
│ │ └── CornerMarkersView.swift<br>
│ └── DocumentPicker.swift<br>
├── ViewModels/<br>
│ └── ScannerViewModel.swift<br>
├── Services/<br>
│ ├── CameraService.swift<br>
│ └── QRScannerDelegate.swift<br>
└── QRCodeScannerModuleApp.swift<br>

## Notes

- This is **part of a larger project called "Budget"**; (see Figma) code shown here is **what I implemented**.
- Intended for **demonstration purposes** only.
- No private data or dependencies are included.
## QR code flow
<img width="863" height="510" alt="QR code flow" src="https://github.com/user-attachments/assets/d0893708-9c1d-43c4-ad21-833afc305c29" />

## ScreenCast
A short screencast demonstrating QR code scanning from a receipt:

https://github.com/user-attachments/assets/7c2510f1-8c49-44e6-ba23-6ee2c18f7cdb

A short screencast demonstrating QR code scanning from an uploaded file with zooming:

https://github.com/user-attachments/assets/1312861e-e7d2-4304-a084-7669482a1760

A short screencast demonstrating QR code scanning failed:

https://github.com/user-attachments/assets/c8ea35cb-cfae-462c-87e6-11de26e37486

## Figma 
[Watch](https://www.figma.com/design/YRhRhSmUwewZ1XGPGXDCs8/%D0%91%D1%8E%D0%B4%D0%B6%D0%B5%D1%82--%D0%90%D0%BA%D1%83%D1%82%D0%B0%D0%BB%D1%8C%D0%BD%D1%8B%D0%B9-?node-id=5174-30913&p=f)


