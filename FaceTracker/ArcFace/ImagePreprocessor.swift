import UIKit

enum ImagePreprocessor {

    static func resize(
        image: UIImage,
        size: CGSize
    ) -> UIImage {

        let format =
            UIGraphicsImageRendererFormat()

        format.scale = 1

        let renderer =
            UIGraphicsImageRenderer(
                size: size,
                format: format
            )

        return renderer.image { _ in

            image.draw(
                in: CGRect(
                    origin: .zero,
                    size: size
                )
            )
        }
    }
}

extension ImagePreprocessor {

    static func rgbData(
        from image: UIImage
    ) -> [Float]? {

        guard let cgImage =
            image.cgImage
        else {
            return nil
        }

        let width = cgImage.width
        let height = cgImage.height

        let bytesPerPixel = 4
        let bytesPerRow =
            bytesPerPixel * width

        var rawData =
            [UInt8](
                repeating: 0,
                count:
                    width
                    *
                    height
                    *
                    bytesPerPixel
            )

        guard let context =
            CGContext(
                data: &rawData,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space:
                    CGColorSpaceCreateDeviceRGB(),
                bitmapInfo:
                    CGImageAlphaInfo.premultipliedLast.rawValue
            )
        else {
            return nil
        }

        context.draw(
            cgImage,
            in: CGRect(
                x: 0,
                y: 0,
                width: width,
                height: height
            )
        )

        var brightnessSum: Float = 0

        for pixel in stride(
            from: 0,
            to: rawData.count,
            by: 4
        ) {

            brightnessSum += Float(rawData[pixel])
            brightnessSum += Float(rawData[pixel + 1])
            brightnessSum += Float(rawData[pixel + 2])
        }

        let meanBrightness =
            brightnessSum
            /
            Float(width * height * 3)

        let targetBrightness: Float = 128

        let correction =
            targetBrightness
            /
            max(meanBrightness, 1)

        for pixel in stride(
            from: 0,
            to: rawData.count,
            by: 4
        ) {

            rawData[pixel] =
                UInt8(
                    min(
                        255,
                        Float(rawData[pixel])
                        * correction
                    )
                )

            rawData[pixel + 1] =
                UInt8(
                    min(
                        255,
                        Float(rawData[pixel + 1])
                        * correction
                    )
                )

            rawData[pixel + 2] =
                UInt8(
                    min(
                        255,
                        Float(rawData[pixel + 2])
                        * correction
                    )
                )
        }

        var result:
            [Float] = []

        result.reserveCapacity(
            3 * width * height
        )

        for channel in 0..<3 {

            for pixel in stride(
                from: channel,
                to: rawData.count,
                by: 4
            ) {

                let value =
                    Float(rawData[pixel])

                result.append(
                    (value - 127.5)
                    / 127.5
                )
            }
        }

        return result
    }
}
