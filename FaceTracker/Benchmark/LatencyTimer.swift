import QuartzCore

enum LatencyTimer {

    static func now() -> Double {
        CACurrentMediaTime()
    }

    static func elapsed(
        from start: Double
    ) -> Double {

        (CACurrentMediaTime() - start) * 1000
    }
}
