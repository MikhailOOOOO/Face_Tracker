import Foundation

struct MKManager: Codable, Sendable {

    let id: Int
    let name: String
}

struct MKLesson: Codable, Sendable {

    let id: Int

    let beginTime: String
    let endTime: String

    let teacherIds: [Int]
}
