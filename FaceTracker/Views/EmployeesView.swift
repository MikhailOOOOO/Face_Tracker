import SwiftUI

struct EmployeesView: View {

    @State private var employees: [Employee] = []

    private let formatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.locale = Locale(
            identifier: "ru_RU"
        )

        formatter.dateStyle = .short
        formatter.timeStyle = .short

        return formatter
    }()

    var body: some View {

        NavigationStack {

            List {

                ForEach(employees) { employee in

                    NavigationLink {

                        EmployeeDetailsView(
                            employee: employee
                        )

                    } label: {

                        HStack(spacing: 12) {

                            EmployeeImageView(
                                fileName: employee.imagePaths.first ?? ""
                            )

                            VStack(
                                alignment: .leading,
                                spacing: 4
                            ) {

                                Text(employee.name)
                                    .font(.headline)

                                if let last =
                                    employee.lastAttendance {

                                    Text(
                                        "Последний приход: \(formatter.string(from: last))"
                                    )
                                    .font(.caption)
                                    .foregroundColor(.green)

                                } else {

                                    Text("Посещений еще не было")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                .onDelete(
                    perform: delete
                )
            }
            .navigationTitle("Сотрудники")
            .onAppear {
                load()
            }
        }
    }

    private func load() {
        employees = EmployeeStore.shared.load()
    }

    private func delete(
        at offsets: IndexSet
    ) {

        var current =
            EmployeeStore.shared.load()

        current.remove(
            atOffsets: offsets
        )

        EmployeeStore.shared.save(
            current
        )
        
        NotificationCenter.default.post(
            name: .employeeDatabaseChanged,
            object: nil
        )

        employees = current
    }
}
