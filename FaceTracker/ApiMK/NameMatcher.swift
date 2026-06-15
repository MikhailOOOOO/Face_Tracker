import Foundation

enum NameMatcher {

    static func normalize(
        _ name: String
    ) -> String {

        let parts =
            name
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .split(separator: " ")

        return parts
            .prefix(2)
            .joined(separator: " ")
            .lowercased()
    }

    static func matches(
        employeeName: String,
        tutorName: String
    ) -> Bool {

        normalize(employeeName)
        ==
        normalize(tutorName)
    }
}
