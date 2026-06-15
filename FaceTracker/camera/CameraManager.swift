import AVFoundation
import UIKit
import CoreImage
import Vision

final class CameraManager: NSObject {

    private var isProcessingFrame = false

    private var lastRecognizedTime: Date = .distantPast

    let session = AVCaptureSession()

    private let context = CIContext()

    private(set) var latestImage: CGImage?
    private(set) var latestFaceImage: CGImage?

    var onFacesDetected: (([CGRect]) -> Void)?
    var onLandmarksDetected: (([VNFaceObservation]) -> Void)?

    var onAutoRecognizeFrame: ((CGImage) -> Void)?
    
    private var debugSavedFaces = 0

    private let output = AVCaptureVideoDataOutput()
    private let landmarkDetector = FaceLandmarkDetector()

    override init() {
        super.init()
        configureSession()
    }
    
    private func cropFace(
        from image: CGImage,
        observation: VNFaceObservation
    ) -> CGImage? {

        let box =
            observation.boundingBox

        let width =
            CGFloat(image.width)

        let height =
            CGFloat(image.height)

        var rect = CGRect(
            x: box.minX * width,
            y: (1 - box.maxY) * height,
            width: box.width * width,
            height: box.height * height
        )

        let padding: CGFloat = 0.25

        let dx =
            rect.width * padding

        let dy =
            rect.height * padding
        
        print(
            "IMAGE:",
            image.width,
            image.height
        )

        print(
            "RAW FACE:",
            Int(box.width * width),
            Int(box.height * height)
        )

        rect =
            rect.insetBy(
                dx: -dx,
                dy: -dy
            )

        rect =
            rect.intersection(
                CGRect(
                    x: 0,
                    y: 0,
                    width: width,
                    height: height
                )
            )

        print(
            "FACE SIZE:",
            Int(rect.width),
            Int(rect.height)
        )

        return image.cropping(
            to: rect
        )
    }

    private func configureSession() {

        session.beginConfiguration()

        guard let camera = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .front
        ) else {
            return
        }

        guard let input =
            try? AVCaptureDeviceInput(device: camera)
        else {
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        }

        output.setSampleBufferDelegate(
            self,
            queue: DispatchQueue(
                label: "video.queue"
            )
        )

        if session.canAddOutput(output) {
            session.addOutput(output)
        }

        if let connection =
            output.connection(with: .video) {

            if connection.isVideoMirroringSupported {
                connection.isVideoMirrored = true
            }
        }

        session.commitConfiguration()
    }
    
    func stop() {
        
        print("🛑 CAMERA STOP")

        DispatchQueue.global(
            qos: .userInitiated
        ).async {

            if self.session.isRunning {

                self.session.stopRunning()
            }
        }
    }
    
    func start() {
        
        print("🟢 CAMERA START")

        DispatchQueue.global(
            qos: .userInitiated
        ).async {

            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }
}

extension CameraManager:
AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {

        guard !isProcessingFrame else {
            return
        }

        isProcessingFrame = true

        guard let pixelBuffer =
            CMSampleBufferGetImageBuffer(
                sampleBuffer
            )
        else {

            isProcessingFrame = false
            return
        }

        var ciImage =
            CIImage(cvPixelBuffer: pixelBuffer)

        if UIDevice.current.userInterfaceIdiom == .phone {

            ciImage = ciImage.oriented(.right)
        }
        
        guard let cgImage =
            context.createCGImage(
                ciImage,
                from: ciImage.extent
            )
        else {

            isProcessingFrame = false
            return
        }

        latestImage = cgImage

        landmarkDetector.detect(
            in: cgImage
        ) { [weak self] observations in

            guard let self else {
                return
            }

            defer {
                self.isProcessingFrame = false
            }

            guard let largestObservation =
                observations.max(
                    by: {
                        $0.boundingBox.width
                        * $0.boundingBox.height
                        <
                        $1.boundingBox.width
                        * $1.boundingBox.height
                    }
                )
            else {

                DispatchQueue.main.async {

                    self.onFacesDetected?([])
                    self.onLandmarksDetected?([])
                }

                return
            }
            
            let now = Date()

            if now.timeIntervalSince(
                lastRecognizedTime
            ) > 1.0 {

                lastRecognizedTime = now

                if let croppedFace =
                    cropFace(
                        from: cgImage,
                        observation: largestObservation
                    ) {
                    
                    self.latestFaceImage = croppedFace

                    DispatchQueue.global(
                        qos: .userInitiated
                    ).async {

                        self.onAutoRecognizeFrame?(
                            croppedFace
                        )
                    }
                }
            }

            DispatchQueue.main.async {

                self.onLandmarksDetected?(
                    [largestObservation]
                )

                self.onFacesDetected?(
                    [
                        largestObservation
                            .boundingBox
                    ]
                )
            }
        }
    }
}
