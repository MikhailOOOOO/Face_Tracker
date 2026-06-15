import Foundation

enum CosineSimilarity {

    static func compare(
        _ a: [Float],
        _ b: [Float]
    ) -> Float {

//        print(
//            "COMPARE:",
//            a.count,
//            b.count
//        )
        
        guard
            a.count == b.count,
            !a.isEmpty
        else {

            return 0
        }

//        print(
//            "NORM A:",
//            norm(a)
//        )
//
//        print(
//            "NORM B:",
//            norm(b)
//        )

        var dot: Float = 0

        var normA: Float = 0

        var normB: Float = 0

        for i in 0..<a.count {

            dot += a[i] * b[i]

            normA += a[i] * a[i]

            normB += b[i] * b[i]
        }

        return dot /
        (
            sqrt(normA)
            *
            sqrt(normB)
        )
    }

    static func norm(
        _ vector: [Float]
    ) -> Float {

        sqrt(
            vector.reduce(0) {
                $0 + $1 * $1
            }
        )
    }
}
