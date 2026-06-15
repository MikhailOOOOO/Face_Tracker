import SwiftUI

struct EmployeeDetailsView: View {

    let employee: Employee

    @State private var currentEmployee: Employee?
    @State private var attendances: [AttendanceRecord] = []

    @State private var showingRenameAlert = false
    @State private var newName = ""
    
    @State private var showingScheduleEditor = false

    private let formatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.locale = Locale(
            identifier: "ru_RU"
        )

        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        return formatter
    }()
    
    private var tutorSchedule:
        TutorSchedule? {

        TutorScheduleStore
            .shared
            .load()
            .first {

                NameMatcher.matches(
                    employeeName:
                        currentEmployee?.name
                        ?? employee.name,
                    tutorName:
                        $0.name
                )
            }
    }

    var body: some View {

        List {

            Section {

                EmployeeImageView(
                    fileName:
                        currentEmployee?.imagePaths.first
                        ??
                        employee.imagePaths.first
                        ??
                        "",
                    size: 300
                )
                .frame(
                    width: 300,
                    height: 300
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: 16
                    )
                )
                .frame(maxWidth: .infinity)
                .buttonStyle(.plain)
                .frame(
                    maxWidth: .infinity
                )

                VStack(
                    alignment: .leading,
                    spacing: 12
                ) {

                    HStack {

                        Text(
                            currentEmployee?.name
                            ?? employee.name
                        )
                        .font(.title2)
                        .bold()

                        Button {

                            newName =
                                currentEmployee?.name
                                ?? employee.name

                            showingRenameAlert = true

                        } label: {

                            Image(
                                systemName:
                                    "pencil.circle.fill"
                            )
                            .font(.title3)
                        }

                        Spacer()
                    }

                    if let tutor =
                        tutorSchedule {

                        VStack(
                            alignment: .leading,
                            spacing: 8
                        ) {

                            Label(
                                "Первый урок: \(tutor.firstLesson)",
                                systemImage: "clock"
                            )

                            if let last =
                                tutor.lastLesson {

                                Label(
                                    "Конец смены: \(last)",
                                    systemImage:
                                        "clock.badge.checkmark"
                                )
                            }

                            Label(
                                "Занятий сегодня: \(tutor.lessonsCount)",
                                systemImage: "book"
                            )
                        }
                        .font(.subheadline)

                        let status =
                            AttendanceAnalyzer
                            .shared
                            .liveStatus(
                                employee:
                                    currentEmployee
                                    ?? employee
                            )

                        HStack {

                            Circle()
                                .fill(
                                    statusColor(status)
                                )
                                .frame(
                                    width: 12,
                                    height: 12
                                )

                            Text(
                                statusTitle(status)
                            )
                        }
                    }
                }
                
                if let schedule =
                    ScheduleStore.shared
                    .schedule(
                        for:
                            currentEmployee?.name
                            ?? employee.name
                    ) {

                    VStack(
                        alignment: .leading,
                        spacing: 8
                    ) {

                        HStack {

                            Text("Расписание")
                                .font(.headline)

                            Button {

                                showingScheduleEditor = true

                            } label: {

                                Image(
                                    systemName:
                                        "pencil.circle.fill"
                                )
                                .font(.title3)
                            }

                            Spacer()
                        }

                        Label(
                            String(
                                format:
                                    "%02d:%02d - %02d:%02d",
                                schedule.startHour,
                                schedule.startMinute,
                                schedule.endHour,
                                schedule.endMinute
                            ),
                            systemImage:
                                "clock.fill"
                        )

                        Label(
                            formatDays(
                                schedule.workingDays
                            ),
                            systemImage:
                                "calendar"
                        )
                    }
                } else if tutorSchedule == nil {

                    Label(
                        "Расписание отсутствует",
                        systemImage:
                            "calendar.badge.exclamationmark"
                    )
                    .foregroundColor(.orange)
                }
            }

            Section("История Посещений") {

                if attendances.isEmpty {

                    Text("Записей о посещениях нет")
                        .foregroundColor(.secondary)

                } else {

                    ForEach(attendances) { attendance in

                        HStack {

                            Text(
                                formatter.string(
                                    from: attendance.date
                                )
                            )

                            Spacer()

                            let status =
                                AttendanceAnalyzer.shared
                                .status(
                                    employeeName:
                                        currentEmployee?.name
                                        ?? employee.name,
                                    arrivalDate:
                                        attendance.date
                                )

                            Text(
                                status == .late
                                ? "Опоздал(-а)"
                                : status == .onTime
                                ? "Вовремя"
                                : "Выходной день"
                            )
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                status == .late
                                ? Color.red.opacity(0.15)
                                : status == .onTime
                                ? Color.green.opacity(0.15)
                                : Color.gray.opacity(0.15)
                            )
                            .foregroundColor(
                                status == .late
                                ? .red
                                : status == .onTime
                                ? .green
                                : .gray
                            )
                            .clipShape(Capsule())
                        }
                    }
                    .onDelete(
                        perform: deleteAttendance
                    )
                }
            }
        }
        .navigationTitle(
            currentEmployee?.name
            ?? employee.name
        )
        .onAppear {
            reload()
        }
        .alert(
            "Переименовать сотрудника",
            isPresented: $showingRenameAlert
        ) {

            TextField(
                "Имя сотрудника",
                text: $newName
            )

            Button("Сохранить") {

                let trimmed =
                    newName.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

                guard !trimmed.isEmpty else {
                    return
                }

                EmployeeStore.shared
                    .renameEmployee(
                        employeeId: employee.id,
                        newName: trimmed
                    )

                MoyKlassService.shared
                    .loadTodaySchedules { _ in

                        reload()
                    }

                reload()
            }

            Button(
                "Закрыть",
                role: .cancel
            ) { }

        } message: {

            Text(
                "Введите новое имя сотрудника"
            )
        }
        .sheet(
            isPresented:
                $showingScheduleEditor
        ) {

            ScheduleEditorView(
                employeeName:
                    currentEmployee?.name
                    ?? employee.name
            )
        }
    }
    
    
    private func statusColor(
        _ status:
        AttendanceAnalyzer.EmployeeLiveStatus
    ) -> Color {

        switch status {

        case .checkedIn:

            return .green

        case .waiting:

            return .yellow

        case .offDuty:

            return .red

        case .finished:

            return .gray
        }
    }

    private func statusTitle(
        _ status:
        AttendanceAnalyzer.EmployeeLiveStatus
    ) -> String {

        switch status {

        case .checkedIn:

            return "На месте"

        case .waiting:

            return "Ожидание сотрудника"

        case .offDuty:

            return "Не работает"

        case .finished:

            return "Закончил(-а) смену"
        }
    }

    private func reload() {

        guard let employee =
            EmployeeStore.shared
            .load()
            .first(where: {
                $0.id == self.employee.id
            })
        else {
            return
        }

        currentEmployee = employee

        attendances =
            employee.attendances
            .sorted {
                $0.date > $1.date
            }
    }

    private func deleteAttendance(
        at offsets: IndexSet
    ) {

        for index in offsets {

            let attendance =
                attendances[index]

            EmployeeStore.shared
                .deleteAttendance(
                    employeeId: employee.id,
                    attendanceId: attendance.id
                )
        }

        reload()
    }
    
    private func formatDays(
        _ days: [Int]
    ) -> String {

        let names: [Int: String] = [

            1: "Пн",
            2: "Вт",
            3: "Ср",
            4: "Чт",
            5: "Пт",
            6: "Сб",
            7: "Вс"
        ]

        return days
            .compactMap {
                names[$0]
            }
            .joined(separator: " ")
    }

}
