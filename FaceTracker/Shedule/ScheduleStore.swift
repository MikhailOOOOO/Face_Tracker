import Foundation

final class ScheduleStore {

    static let shared =
        ScheduleStore()

    private static let fileURL: URL = {

        FileManager.default
            .urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0]
            .appendingPathComponent(
                "schedules.json"
            )
    }()

    private var schedules:
        [EmployeeSchedule]

    private init() {

        let loaded =
            Self.load()

        if loaded.isEmpty {

            schedules =
                Self.defaultSchedules

            save()

        } else {

            schedules = loaded
        }
    }

    private static let defaultSchedules:
        [EmployeeSchedule] = [

        EmployeeSchedule(
            name: "Суслопаров Сергей",
            workingDays: [1,2,3,4,7],
            startHour: 9,
            startMinute: 0,
            endHour: 18,
            endMinute: 0
        ),

        EmployeeSchedule(
            name: "Макарова Варвара",
            workingDays: [1,4,5,6,7],
            startHour: 10,
            startMinute: 0,
            endHour: 19,
            endMinute: 0
        ),

        EmployeeSchedule(
            name: "Луиза Владиславовна",
            workingDays: [6,7],
            startHour: 7,
            startMinute: 45,
            endHour: 20,
            endMinute: 0
        ),

        EmployeeSchedule(
            name: "Карина Миронова",
            workingDays: [1,2,3,4,5],
            startHour: 7,
            startMinute: 45,
            endHour: 20,
            endMinute: 0
        ),

        EmployeeSchedule(
            name: "Титова Анастасия",
            workingDays: [2,3,4,5,6],
            startHour: 10,
            startMinute: 0,
            endHour: 19,
            endMinute: 0
        )
    ]

    func schedule(
        for employeeName: String
    ) -> EmployeeSchedule? {

        schedules.first {
            $0.name == employeeName
        }
    }

    func allSchedules()
    -> [EmployeeSchedule] {

        schedules
    }

    func update(
        _ schedule: EmployeeSchedule
    ) {

        if let index =
            schedules.firstIndex(
                where: {
                    $0.name == schedule.name
                }
            ) {

            schedules[index] =
                schedule

        } else {

            schedules.append(
                schedule
            )
        }

        save()
    }

    private func save() {

        guard let data =
            try? JSONEncoder()
            .encode(schedules)
        else {
            return
        }

        try? data.write(
            to: Self.fileURL
        )
    }

    private static func load()
    -> [EmployeeSchedule] {

        guard let data =
            try? Data(
                contentsOf: Self.fileURL
            )
        else {

            return []
        }

        return (
            try? JSONDecoder()
                .decode(
                    [EmployeeSchedule].self,
                    from: data
                )
        ) ?? []
    }
}
