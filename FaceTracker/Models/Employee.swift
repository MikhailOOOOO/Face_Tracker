import Foundation

struct Employee: Codable, Identifiable {

    let id: UUID

    var name: String

    var imagePaths: [String]
    
    var adaptiveEmbedding: [Float]?

    var attendances: [AttendanceRecord]

    init(
        id: UUID,
        name: String,
        imagePaths: [String],
        adaptiveEmbedding: [Float]? = nil,
        attendances: [AttendanceRecord] = []
    ) {
        self.id = id
        self.name = name
        self.imagePaths = imagePaths
        self.adaptiveEmbedding = adaptiveEmbedding
        self.attendances = attendances
    }

    var lastAttendance: Date? {
        attendances
            .sorted { $0.date > $1.date }
            .first?
            .date
    }

    func hasAttendanceToday() -> Bool {

        let calendar = Calendar.current

        return attendances.contains {
            calendar.isDateInToday($0.date)
        }
    }
}
