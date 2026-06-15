import Foundation

final class BenchmarkManager {

    static let shared = BenchmarkManager()

    private init() {}

    private var metrics: [String: BenchmarkMetrics] = [:]
    
    func startBenchmark(
        modelName: String
    ) {

        metrics[modelName] =
            BenchmarkMetrics(
                modelName: modelName
            )
    }
    
    func addLatency(
        _ value: Double,
        modelName: String
    ) {

        metrics[modelName]?
            .latencySamples
            .append(value)
    }
    
    func addSearchTime(
        _ value: Double,
        modelName: String
    ) {

        metrics[modelName]?
            .searchSamples
            .append(value)
    }
    
    func addFPS(
        _ value: Double,
        modelName: String
    ) {

        metrics[modelName]?
            .fpsSamples
            .append(value)
    }
    
    func averageLatency(
        modelName: String
    ) -> Double {

        guard let values =
            metrics[modelName]?
                .latencySamples,
              !values.isEmpty
        else {
            return 0
        }

        return values.reduce(0, +)
            / Double(values.count)
    }
    
    func printSummary(
        modelName: String
    ) {

        let samples =
            sampleCount(
                modelName: modelName
            )

        let mean =
            averageLatency(
                modelName: modelName
            )

        let median =
            medianLatency(
                modelName: modelName
            )

        let min =
            minLatency(
                modelName: modelName
            )

        let max =
            maxLatency(
                modelName: modelName
            )
        
        let std =
            standardDeviationLatency(
                modelName: modelName
            )

        let p95 =
            p95Latency(
                modelName: modelName
            )
    }
    
    func sampleCount(
        modelName: String
    ) -> Int {

        metrics[modelName]?
            .latencySamples
            .count ?? 0
    }
    
    func minLatency(
        modelName: String
    ) -> Double {

        metrics[modelName]?
            .latencySamples
            .min() ?? 0
    }
    
    func maxLatency(
        modelName: String
    ) -> Double {

        metrics[modelName]?
            .latencySamples
            .max() ?? 0
    }
    
    func medianLatency(
        modelName: String
    ) -> Double {

        guard let values =
            metrics[modelName]?
                .latencySamples,
              !values.isEmpty
        else {
            return 0
        }

        let sorted =
            values.sorted()

        let middle =
            sorted.count / 2

        if sorted.count % 2 == 0 {

            return (
                sorted[middle - 1]
                +
                sorted[middle]
            ) / 2

        } else {

            return sorted[middle]
        }
    }
    
    func standardDeviationLatency(
        modelName: String
    ) -> Double {

        guard let values =
            metrics[modelName]?
                .latencySamples,
              values.count > 1
        else {
            return 0
        }

        let mean =
            values.reduce(0, +)
            / Double(values.count)

        let variance =
            values
                .map {
                    pow($0 - mean, 2)
                }
                .reduce(0, +)
            / Double(values.count)

        return sqrt(variance)
    }
    
    func p95Latency(
        modelName: String
    ) -> Double {

        guard let values =
            metrics[modelName]?
                .latencySamples,
              !values.isEmpty
        else {
            return 0
        }

        let sorted =
            values.sorted()

        let index =
            Int(
                Double(sorted.count - 1)
                * 0.95
            )

        return sorted[index]
    }
}
