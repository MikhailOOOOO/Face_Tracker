import Foundation

final class TutorScheduleStore {

    static let shared =
        TutorScheduleStore()

    private let key =
        "tutor_schedules"

    func save(
        _ schedules: [TutorSchedule]
    ) {

        guard let data =
            try? JSONEncoder()
            .encode(schedules)
        else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: key
        )
    }

    func load() -> [TutorSchedule] {

        guard let data =
            UserDefaults.standard.data(
                forKey: key
            )
        else {
            return []
        }

        return (
            try? JSONDecoder()
            .decode(
                [TutorSchedule].self,
                from: data
            )
        ) ?? []
    }
}
