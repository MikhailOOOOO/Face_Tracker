import UIKit

final class EmployeeRecognizer {
    
    init() {

        do {

            try arcFace.load()

            print("✅ ArcFace loaded")

        } catch {

            print(
                "❌ ArcFace load error:",
                error
            )
        }
    }
    
    private(set) var lastRecognizedEmbedding:
        [Float]?

    private(set) var lastRecognizedEmployeeId:
        UUID?
    
    private let arcFace =
        ArcFaceModel()
    
    private var cachedFeatures:
        [EmployeeFeature] = []

    func recognize(
        image: CGImage
    ) -> Employee? {
        
        print("recognize")

        let uiImage =
            UIImage(
                cgImage: image
            )

        guard let currentEmbedding =
            try? arcFace
                .createEmbedding(
                    from: uiImage
                )
        
        else {

            return nil
        }
        print(
            "EMBEDDING COUNT:",
            currentEmbedding.count
        )

        var bestMatch: Employee?

        var bestSimilarity: Float = -1

        var secondBestSimilarity: Float = -1

        for item in cachedFeatures {

            var similarities: [Float] = []

            let allEmbeddings =
                item.embeddings

            for (index, embedding) in
                allEmbeddings.enumerated() {

                let similarity =
                    CosineSimilarity.compare(
                        currentEmbedding,
                        embedding
                    )

//                print(
//                    item.employee.name,
//                    "photo",
//                    index,
//                    "=",
//                    similarity
//                )

                similarities.append(
                    similarity
                )
            }

            guard let similarity =
                similarities.max()
            else {
                continue
            }

            print(
                item.employee.name,
                "BEST PHOTO =",
                similarity
            )

            if similarity > bestSimilarity {

                secondBestSimilarity =
                    bestSimilarity

                bestSimilarity =
                    similarity

                bestMatch =
                    item.employee

            } else if similarity > secondBestSimilarity {

                secondBestSimilarity =
                    similarity
            }

            print(
                "BEST:",
                bestMatch?.name ?? "nil",
                bestSimilarity
            )

            print(
                "SECOND:",
                secondBestSimilarity
            )

            print(
                "GAP:",
                bestSimilarity - secondBestSimilarity
            )
        }

        print(
            "best:",
            bestMatch?.name ?? "nil",
            "similarity:",
            bestSimilarity
        )

        let similarityThreshold:
            Float = 0.80

        let confidenceGap:
            Float = 0.03

        guard
            bestSimilarity >
            similarityThreshold
        else {

            return nil
        }

        if secondBestSimilarity > 0 {

            guard
                bestSimilarity
                - secondBestSimilarity
                >
                confidenceGap
            else {

                return nil
            }
        }
        
        if let employee = bestMatch {

            lastRecognizedEmployeeId =
                employee.id

            lastRecognizedEmbedding =
                currentEmbedding
        }

        return bestMatch
    }
    
    func reloadCache() {

        let employees =
            EmployeeStore.shared.load()

        cachedFeatures.removeAll()

        for employee in employees {

            var embeddings:
                [[Float]] = []

            for path in employee.imagePaths {

                guard let image =
                    ImageLoader.shared
                    .loadImage(named: path)
                else {
                    continue
                }

                guard let embedding =
                    try? arcFace
                        .createEmbedding(
                            from: image
                        )
                else {
                    continue
                }
                
                print(
                    employee.name,
                    "embedding size:",
                    embedding.count
                )

                embeddings.append(
                    embedding
                )
            }
            
            if let adaptive =
                employee.adaptiveEmbedding {

                embeddings.append(
                    adaptive
                )

                print(
                    employee.name,
                    "adaptive embedding loaded"
                )
            }

            guard !embeddings.isEmpty
            else {
                continue
            }

            cachedFeatures.append(
                EmployeeFeature(
                    employee: employee,
                    embeddings: embeddings
                )
            )
        }

        print(
            "✅ Cached employees: \(cachedFeatures.count)"
        )
        
        
    }
    
    func updateAdaptiveEmbedding(
        employeeId: UUID,
        embedding: [Float]
    ) {

        guard let index =
            cachedFeatures.firstIndex(
                where: {
                    $0.employee.id == employeeId
                }
            )
        else {
            return
        }

        if cachedFeatures[index]
            .embeddings.count > 5 {

            cachedFeatures[index]
                .embeddings.removeLast()
        }

        cachedFeatures[index]
            .embeddings.append(
                embedding
            )

        print(
            "✅ Adaptive embedding updated"
        )
    }
}
