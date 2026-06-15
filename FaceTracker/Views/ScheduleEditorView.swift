import SwiftUI

struct ScheduleEditorView: View {

    let employeeName: String

    @Environment(\.dismiss)
    private var dismiss

    @State private var selectedDays:
        Set<Int> = []

    @State private var startTime =
        Date()

    @State private var endTime =
        Date()

    private let days: [(Int, String)] = [

        (1, "Пн"),
        (2, "Вт"),
        (3, "Ср"),
        (4, "Чт"),
        (5, "Пт"),
        (6, "Сб"),
        (7, "Вс")
    ]

    var body: some View {

        NavigationStack {

            Form {

                Section("Рабочие дни") {

                    ForEach(
                        days,
                        id: \.0
                    ) { day in

                        Button {

                            if selectedDays
                                .contains(day.0) {

                                selectedDays
                                    .remove(day.0)

                            } else {

                                selectedDays
                                    .insert(day.0)
                            }

                        } label: {

                            HStack {

                                Text(day.1)

                                Spacer()

                                if selectedDays
                                    .contains(day.0) {

                                    Image(
                                        systemName:
                                            "checkmark.circle.fill"
                                    )
                                    .foregroundColor(
                                        .green
                                    )
                                }
                            }
                        }
                    }
                }

                Section("Начало смены") {

                    DatePicker(
                        "",
                        selection: $startTime,
                        displayedComponents: .hourAndMinute
                    )
                }

                Section("Конец смены") {

                    DatePicker(
                        "",
                        selection: $endTime,
                        displayedComponents: .hourAndMinute
                    )
                }
            }
            .navigationTitle(
                "Расписание"
            )
            .navigationBarTitleDisplayMode(
                .inline
            )
            .toolbar {

                ToolbarItem(
                    placement: .cancellationAction
                ) {

                    Button("Отмена") {

                        dismiss()
                    }
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {

                    Button("Сохранить") {

                        save()
                    }
                }
            }
            .onAppear {

                load()
            }
        }
    }

    private func load() {

        guard let schedule =
            ScheduleStore.shared
            .schedule(
                for: employeeName
            )
        else {

            selectedDays = []

            return
        }

        selectedDays =
            Set(schedule.workingDays)

        let calendar =
            Calendar.current

        startTime =
            calendar.date(
                bySettingHour:
                    schedule.startHour,
                minute:
                    schedule.startMinute,
                second: 0,
                of: Date()
            ) ?? Date()

        endTime =
            calendar.date(
                bySettingHour:
                    schedule.endHour,
                minute:
                    schedule.endMinute,
                second: 0,
                of: Date()
            ) ?? Date()
    }

    private func save() {

        let calendar =
            Calendar.current

        let startHour =
            calendar.component(
                .hour,
                from: startTime
            )

        let startMinute =
            calendar.component(
                .minute,
                from: startTime
            )

        let endHour =
            calendar.component(
                .hour,
                from: endTime
            )

        let endMinute =
            calendar.component(
                .minute,
                from: endTime
            )

        let schedule =
            EmployeeSchedule(
                name: employeeName,
                workingDays:
                    selectedDays
                    .sorted(),
                startHour:
                    startHour,
                startMinute:
                    startMinute,
                endHour:
                    endHour,
                endMinute:
                    endMinute
            )

        ScheduleStore.shared
            .update(schedule)

        dismiss()
    }
}
