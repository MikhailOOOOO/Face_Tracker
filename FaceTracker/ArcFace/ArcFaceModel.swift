import Foundation
import UIKit
import OnnxRuntimeBindings

final class ArcFaceModel: FaceRecognitionModel {

    let name = "ArcFace"

    private var env: ORTEnv?
    private var session: ORTSession?

    func load() throws {

        guard let modelPath =
            Bundle.main.path(
                forResource: "w600k_r50",
                ofType: "onnx"
            )
        else {

            throw NSError(
                domain: "ArcFace",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Model not found"
                ]
            )
        }

        let env =
            try ORTEnv(
                loggingLevel: .warning
            )

        let options =
            try ORTSessionOptions()

        let session =
            try ORTSession(
                env: env,
                modelPath: modelPath,
                sessionOptions: options
            )

        self.env = env
        self.session = session
    }
    
    func createEmbedding(
        from image: UIImage
    ) throws -> [Float] {

        print("🔥 ARCFACE EMBEDDING")

        return try createEmbedding(
            fromFace: image
        )
    }

    func createEmbedding(
        fromFace face: UIImage
    ) throws -> [Float] {

        guard let session else {

            throw NSError(
                domain: "ArcFace",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Model not loaded"
                ]
            )
        }

        let resized =
            ImagePreprocessor.resize(
                image: face,
                size: CGSize(
                    width: 112,
                    height: 112
                )
            )
        

        guard let inputData =
            ImagePreprocessor.rgbData(
                from: resized
            )
        else {

            throw NSError(
                domain: "ArcFace",
                code: 3,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Preprocessing failed"
                ]
            )
        }

        let shape: [NSNumber] = [
            1,
            3,
            112,
            112
        ]

        let tensorData =
            Data(
                bytes: inputData,
                count:
                    inputData.count
                    *
                    MemoryLayout<Float>.size
            )

        let tensor =
            try ORTValue(
                tensorData:
                    NSMutableData(
                        data: tensorData
                    ),
                elementType: .float,
                shape: shape
            )
        
        let outputs = try session.run(
            withInputs: [
                "input.1": tensor
            ],
            outputNames: [
                "683"
            ],
            runOptions: nil
        )

        guard let output =
            outputs["683"]
        else {

            throw NSError(
                domain: "ArcFace",
                code: 4
            )
        }

        let data =
            try output.tensorData()

        let floatCount =
            data.length
            /
            MemoryLayout<Float>.size

        let embedding =
            data.bytes.bindMemory(
                to: Float.self,
                capacity: floatCount
            )

        return Array(
            UnsafeBufferPointer(
                start: embedding,
                count: floatCount
            )
        )
        
    }
}
