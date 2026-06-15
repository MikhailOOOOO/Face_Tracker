import SwiftUI
import AVFoundation

struct CameraView: UIViewRepresentable {

    let cameraManager: CameraManager

    func makeUIView(context: Context) -> PreviewView {

        let view = PreviewView()

        view.videoPreviewLayer.session = cameraManager.session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        
        if let connection = view.videoPreviewLayer.connection {

            connection.videoRotationAngle =
                UIDevice.current.userInterfaceIdiom == .pad
                ? 180
                : 0
        }

        cameraManager.start()

        return view
    }

    func updateUIView(
        _ uiView: PreviewView,
        context: Context
    ) {
    }
}
