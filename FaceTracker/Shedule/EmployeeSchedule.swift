import Foundation

struct EmployeeSchedule: Codable, Identifiable {

    let id: UUID

    var name: String

    var workingDays: [Int]

    var startHour: Int
    var startMinute: Int

    var endHour: Int
    var endMinute: Int

    init(
        id: UUID = UUID(),
        name: String,
        workingDays: [Int],
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int
    ) {

        self.id = id
        self.name = name
        self.workingDays = workingDays
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
    }
}
