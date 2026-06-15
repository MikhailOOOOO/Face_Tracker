import UIKit

final class ImageLoader {

    static let shared = ImageLoader()

    private init() {}

    func loadImage(
        named fileName: String
    ) -> UIImage? {

        let url =
            FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0]
            .appendingPathComponent(fileName)

        return UIImage(contentsOfFile: url.path)
    }
}
