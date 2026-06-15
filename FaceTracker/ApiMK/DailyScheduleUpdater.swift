import Foundation

final class DailyScheduleUpdater {

    static let shared =
        DailyScheduleUpdater()

    private init() { }

    private var timer: Timer?

    func start() {

        scheduleNextUpdate()
    }

    private func scheduleNextUpdate() {

        let calendar =
            Calendar.current

        let now = Date()

        let nextUpdate =
            calendar.date(
                bySettingHour: 0,
                minute: 5,
                second: 0,
                of: now
            )!

        let fireDate =
            nextUpdate > now
            ? nextUpdate
            : calendar.date(
                byAdding: .day,
                value: 1,
                to: nextUpdate
            )!

        let interval =
            fireDate.timeIntervalSince(now)

        timer?.invalidate()

        timer = Timer.scheduledTimer(
            withTimeInterval: interval,
            repeats: false
        ) { _ in

            self.refreshSchedules()

            self.scheduleNextUpdate()
        }
    }

    private func refreshSchedules() {

        MoyKlassService
            .shared
            .getToken { success in

                guard success else {

                    print(
                        "❌ Token refresh failed"
                    )

                    return
                }

                print(
                    "✅ Token refreshed"
                )

                MoyKlassService
                    .shared
                    .loadTodaySchedules { schedules in

                        print(
                            "🔄 Daily update:",
                            schedules.count
                        )
                    }
            }
    }
}
