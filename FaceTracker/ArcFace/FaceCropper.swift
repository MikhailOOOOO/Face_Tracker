import UIKit
import Vision

enum FaceCropper {

    static func cropFace(
        from image: UIImage
    ) -> UIImage? {

        guard let cgImage =
            image.cgImage
        else {
            return nil
        }

        let request =
            VNDetectFaceRectanglesRequest()

        let handler =
            VNImageRequestHandler(
                cgImage: cgImage,
                options: [:]
            )

        do {

            try handler.perform(
                [request]
            )

        } catch {

            print(error)

            return nil
        }

        guard let face =
            request.results?.first
        else {

            print(
                "No face found"
            )

            return nil
        }

        let box =
            face.boundingBox

        let width =
            CGFloat(cgImage.width)

        let height =
            CGFloat(cgImage.height)

        var rect =
            CGRect(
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

        guard let cropped =
            cgImage.cropping(
                to: rect
            )
        else {

            return nil
        }

        return UIImage(
            cgImage: cropped
        )
    }
}
