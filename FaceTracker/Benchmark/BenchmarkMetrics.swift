import Foundation

struct BenchmarkMetrics {

    var modelName: String

    var latencySamples: [Double] = []

    var searchSamples: [Double] = []

    var identificationSamples: [Double] = []

    var fpsSamples: [Double] = []

    var initializationTime: Double?

    var warmupTime: Double?
}

