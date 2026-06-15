import Vision

final class FaceLandmarkDetector {

    func detect(
        in image: CGImage,
        completion: @escaping ([VNFaceObservation]) -> Void
    ) {

        let request = VNDetectFaceLandmarksRequest { request, error in

            guard error == nil else {
                completion([])
                return
            }

            completion(
                request.results as? [VNFaceObservation] ?? []
            )
        }

        if #available(iOS 16.0, *) {
            request.revision = VNDetectFaceLandmarksRequestRevision3
        }

        let handler = VNImageRequestHandler(
            cgImage: image,
            orientation: .up
        )

        do {
            try handler.perform([request])
        } catch {
            completion([])
        }
    }
}
