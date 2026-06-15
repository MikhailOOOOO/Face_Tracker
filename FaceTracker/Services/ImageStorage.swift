import UIKit

final class ImageStorage {

    static let shared = ImageStorage()

    private init() {}

    func save(
        image: CGImage,
        employeeId: UUID
    ) -> String? {

        let uiImage = UIImage(cgImage: image)

        guard let data =
            uiImage.jpegData(compressionQuality: 0.9)
        else {
            return nil
        }

        let fileName = "\(employeeId).jpg"

        let url =
            FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0]
            .appendingPathComponent(fileName)

        try? data.write(to: url)

        return fileName
    }
}
