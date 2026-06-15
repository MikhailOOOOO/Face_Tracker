import UIKit

protocol FaceRecognitionModel {

    var name: String { get }

    func load() throws

    func createEmbedding(
        from image: UIImage
    ) throws -> [Float]

    func createEmbedding(
        fromFace face: UIImage
    ) throws -> [Float]
}
