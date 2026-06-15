import Foundation

struct TutorSchedule: Codable {

    let teacherId: Int

    let name: String

    let firstLesson: String

    let lastLesson: String?

    let lessonsCount: Int
}
