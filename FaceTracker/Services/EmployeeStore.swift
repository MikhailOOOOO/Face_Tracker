import Foundation

final class EmployeeStore {

    static let shared = EmployeeStore()

    private init() {}

    private let fileName = "employees.json"

    private var fileURL: URL {

        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        .appendingPathComponent(fileName)
    }

    func save(_ employees: [Employee]) {

        guard let data =
            try? JSONEncoder().encode(employees)
        else {
            return
        }

        try? data.write(to: fileURL)
    }

    func load() -> [Employee] {

        guard let data =
            try? Data(contentsOf: fileURL)
        else {
            return []
        }

        if let employees =
            try? JSONDecoder()
            .decode([Employee].self, from: data)
        {
            return employees
        }

        return migrateOldDatabase(data)
    }

    private func migrateOldDatabase(
        _ data: Data
    ) -> [Employee] {

        struct OldEmployee: Codable {

            let id: UUID

            let name: String

            let imagePath: String
        }

        guard let oldEmployees =
            try? JSONDecoder()
            .decode([OldEmployee].self, from: data)
        else {
            return []
        }

        let converted = oldEmployees.map {

            Employee(
                id: $0.id,
                name: $0.name,
                imagePaths: [$0.imagePath],
                attendances: []
            )
        }

        save(converted)

        return converted
    }

    func markAttendance(
        employeeId: UUID
    ) {

        var employees = load()

        guard let index =
            employees.firstIndex(
                where: {
                    $0.id == employeeId
                }
            )
        else {
            return
        }

        if employees[index]
            .hasAttendanceToday() {

            return
        }

        let employee =
            employees[index]

        let status =
            AttendanceAnalyzer
            .shared
            .status(
                employeeName:
                    employee.name,
                arrivalDate:
                    Date()
            )

        let wasLate =
            status == .late

        employees[index]
            .attendances
            .append(
                AttendanceRecord(
                    wasLate: wasLate
                )
            )

        save(employees)
    }
    
    func deleteAttendance(
        employeeId: UUID,
        attendanceId: UUID
    ) {

        var employees = load()

        guard let employeeIndex =
            employees.firstIndex(
                where: { $0.id == employeeId }
            )
        else {
            return
        }

        employees[employeeIndex]
            .attendances
            .removeAll {
                $0.id == attendanceId
            }

        save(employees)
    }
    
    func renameEmployee(
        employeeId: UUID,
        newName: String
    ) {

        var employees = load()

        guard let index =
            employees.firstIndex(
                where: { $0.id == employeeId }
            )
        else {
            return
        }

        employees[index].name = newName

        save(employees)
    }
    
    func updateAdaptiveEmbedding(
        employeeId: UUID,
        embedding: [Float]
    ) {

        var employees = load()

        guard let index =
            employees.firstIndex(
                where: {
                    $0.id == employeeId
                }
            )
        else {
            return
        }

        employees[index]
            .adaptiveEmbedding =
            embedding

        save(employees)
    }
}
