import Foundation

struct AttendanceRecord:
    Codable,
    Identifiable {

    let id: UUID

    let date: Date

    let wasLate: Bool

    init(
        date: Date = Date(),
        wasLate: Bool = false
    ) {

        self.id = UUID()
        self.date = date
        self.wasLate = wasLate
    }
}
