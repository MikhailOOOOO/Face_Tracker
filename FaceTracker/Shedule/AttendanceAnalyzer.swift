import Foundation

enum AttendanceStatus {

    case onTime
    case late
    case noSchedule
}

final class AttendanceAnalyzer {

    static let shared =
        AttendanceAnalyzer()

    private init() {}

    func status(
        employeeName: String,
        arrivalDate: Date
    ) -> AttendanceStatus {

        // MARK: Менеджеры

        if let schedule =
            ScheduleStore.shared
            .schedule(
                for: employeeName
            ) {

            let calendar =
                Calendar.current

            let appleWeekday =
                calendar.component(
                    .weekday,
                    from: arrivalDate
                )

            let weekday =
                appleWeekday == 1
                ? 7
                : appleWeekday - 1

            guard schedule
                .workingDays
                .contains(weekday)
            else {

                return .noSchedule
            }

            let shiftStart =
                calendar.date(
                    bySettingHour:
                        schedule.startHour,
                    minute:
                        schedule.startMinute,
                    second: 0,
                    of: arrivalDate
                )!

            return arrivalDate > shiftStart
                ? .late
                : .onTime
        }

        // MARK: Преподаватели

        guard let tutor =
            tutorSchedule(
                for: employeeName
            )
        else {

            return .noSchedule
        }

        let parts =
            tutor.firstLesson
            .split(separator: ":")

        guard parts.count >= 2,
              let hour =
                Int(parts[0]),
              let minute =
                Int(parts[1])
        else {

            return .noSchedule
        }

        let lessonStart =
            Calendar.current.date(
                bySettingHour: hour,
                minute: minute,
                second: 0,
                of: arrivalDate
            )!

        return arrivalDate > lessonStart
            ? .late
            : .onTime
    }
    
    func isWorkingNow(
        employeeName: String
    ) -> Bool {

        guard let schedule =
            ScheduleStore.shared
            .schedule(
                for: employeeName
            )
        else {
            return false
        }

        let calendar =
            Calendar.current

        let appleWeekday =
            calendar.component(
                .weekday,
                from: Date()
            )

        let weekday =
            appleWeekday == 1
            ? 7
            : appleWeekday - 1

        guard schedule
            .workingDays
            .contains(weekday)
        else {
            return false
        }

        let now =
            calendar.dateComponents(
                [.hour, .minute],
                from: Date()
            )

        let currentMinutes =
            (now.hour ?? 0) * 60
            + (now.minute ?? 0)

        let startMinutes =
            schedule.startHour * 60
            + schedule.startMinute

        let endMinutes =
            schedule.endHour * 60
            + schedule.endMinute

        return currentMinutes >= startMinutes
            && currentMinutes < endMinutes
    }
    
    enum EmployeeLiveStatus {
        case checkedIn
        case waiting
        case offDuty
        case finished
    }
    
    private func tutorSchedule(
        for employeeName: String
    ) -> TutorSchedule? {

        TutorScheduleStore
            .shared
            .load()
            .first {

                NameMatcher.matches(
                    employeeName: employeeName,
                    tutorName: $0.name
                )
            }
    }
    
    private func minutes(
        from time: String
    ) -> Int? {

        let parts =
            time.split(separator: ":")

        guard parts.count >= 2,
              let hour =
                Int(parts[0]),
              let minute =
                Int(parts[1])
        else {
            return nil
        }

        return hour * 60 + minute
    }
    
    func liveStatus(
        employee: Employee
    ) -> EmployeeLiveStatus {

        if let schedule =
            ScheduleStore.shared
            .schedule(
                for: employee.name
            ) {

            let calendar =
                Calendar.current

            let appleWeekday =
                calendar.component(
                    .weekday,
                    from: Date()
                )

            let weekday =
                appleWeekday == 1
                ? 7
                : appleWeekday - 1

            guard schedule
                .workingDays
                .contains(weekday)
            else {

                return .offDuty
            }

            let now =
                calendar.dateComponents(
                    [.hour, .minute],
                    from: Date()
                )

            let currentMinutes =
                (now.hour ?? 0) * 60
                + (now.minute ?? 0)

            let startMinutes =
                schedule.startHour * 60
                + schedule.startMinute

            let endMinutes =
                schedule.endHour * 60
                + schedule.endMinute

            if employee.hasAttendanceToday() {

                return .checkedIn
            }

            if currentMinutes < startMinutes {

                return .waiting
            }

            if currentMinutes > endMinutes {

                return .finished
            }

            return .waiting
        }

        guard let tutor =
            tutorSchedule(
                for: employee.name
            )
        else {

            return .offDuty
        }

        guard let start =
            minutes(
                from:
                    tutor.firstLesson
            )
        else {

            return .offDuty
        }

        guard let endTime =
            tutor.lastLesson,
              let end =
                minutes(
                    from: endTime
                )
        else {

            return .offDuty
        }

        let now =
            Calendar.current
            .dateComponents(
                [.hour, .minute],
                from: Date()
            )

        let currentMinutes =
            (now.hour ?? 0) * 60
            + (now.minute ?? 0)

        if employee.hasAttendanceToday() {

            if currentMinutes > end {

                return .finished
            }

            return .checkedIn
        }

        if currentMinutes < start {

            return .waiting
        }

        if currentMinutes > end {

            return .finished
        }

        return .waiting
    }
}
