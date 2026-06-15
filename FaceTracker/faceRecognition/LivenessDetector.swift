import Vision
import CoreGraphics

final class LivenessDetector {

    private var eyeWasClosed = false
    private var closedFrameCount = 0

    var onBlinkDetected: (() -> Void)?

    func process(_ observation: VNFaceObservation) {

        guard
            let leftEye = observation.landmarks?.leftEye,
            let rightEye = observation.landmarks?.rightEye
        else {
            return
        }

        let leftEAR = eyeAspectRatio(leftEye)
        let rightEAR = eyeAspectRatio(rightEye)

        let ear = (leftEAR + rightEAR) / 2

        let closedThreshold: CGFloat = 0.18
        let openThreshold: CGFloat = 0.24

        if ear < closedThreshold {

            eyeWasClosed = true
            closedFrameCount += 1

        } else if ear > openThreshold {

            if eyeWasClosed && closedFrameCount >= 2 {

                onBlinkDetected?()
            }

            eyeWasClosed = false
            closedFrameCount = 0
        }
    }

    private func eyeAspectRatio(
        _ eye: VNFaceLandmarkRegion2D
    ) -> CGFloat {

        let points = eye.normalizedPoints

        guard points.count >= 6 else {
            return 1
        }

        let horizontal =
            distance(points[0], points[3])

        let vertical1 =
            distance(points[1], points[5])

        let vertical2 =
            distance(points[2], points[4])

        guard horizontal > 0 else {
            return 1
        }

        return (vertical1 + vertical2) / (2 * horizontal)
    }

    private func distance(
        _ p1: CGPoint,
        _ p2: CGPoint
    ) -> CGFloat {

        let dx = p1.x - p2.x
        let dy = p1.y - p2.y

        return sqrt(dx * dx + dy * dy)
    }
}
