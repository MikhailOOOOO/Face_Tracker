import SwiftUI
import Vision
import Combine

struct ContentView: View {
    
    // MARK: - currentTime
    
    @State private var currentTime = Date()

    private let timer =
        Timer.publish(
            every: 1,
            on: .main,
            in: .common
        )
        .autoconnect()
    
    private let timeFormatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.dateFormat = "HH:mm:ss"

        return formatter
    }()
    
    // MARK: - API
    @State private var refreshId = UUID()
    @ObservedObject
    private var moyKlassState =
        MoyKlassState.shared

    // MARK: - Liveness

    private let livenessDetector = LivenessDetector()
    
    @State private var blinkDebug = false
    
    private var sortedEmployees: [Employee] {

        employees.sorted {

            let left =
                AttendanceAnalyzer.shared
                .liveStatus(employee: $0)

            let right =
                AttendanceAnalyzer.shared
                .liveStatus(employee: $1)

            return priority(left)
                <
                priority(right)
        }
    }

    private func priority(
        _ status:
        AttendanceAnalyzer.EmployeeLiveStatus
    ) -> Int {

        switch status {

        case .checkedIn:
            return 0

        case .waiting:
            return 1

        case .offDuty:
            return 2

        case .finished:
            return 3
        }
    }

    // MARK: - Vision
    
    @State private var showingPhotoPreview = false
    
    @State private var registrationImages: [CGImage] = []
    @State private var registrationStep = 0
    @State private var registrationHint =
        "Смотрите прямо в камеру"
    @State private var showCancelRegistrationAlert = false
    
    @State private var faces: [CGRect] = []
    @State private var observations: [VNFaceObservation] = []
    

    // MARK: - Recognition

    @State private var recognizedName = ""
    @State private var recognizedEmployee: Employee?

    // MARK: - Registration

    @State private var showingNameDialog = false

    @State private var employeeName = ""

    // MARK: - Services
    
    private let russianDateFormatter: DateFormatter = {

        let formatter = DateFormatter()

        formatter.locale = Locale(
            identifier: "ru_RU"
        )

        formatter.dateFormat =
            "d MMMM yyyy"

        return formatter
    }()
    
    @State private var showDuplicateAlert = false
    @State private var showNoFaceAlert = false
    
    @State private var showingPasswordAlert = false
    @State private var enteredPassword = ""
    @State private var openEmployeesDatabase = false
    
    @State private var showWrongPasswordAlert = false
    
    @State private var isDatabaseOpen = false
    
    @State private var employees: [Employee] = []
    
    @State private var showEmployeesPanel = false

    private let cameraManager = CameraManager()
    private let recognizer = EmployeeRecognizer()
    
    private var isCheckedInToday: Bool {
        recognizedEmployee?.hasAttendanceToday() ?? false
    }
    
    private func reloadEmployees() {

        employees =
            EmployeeStore.shared.load()
    }

    var body: some View {

        NavigationStack {

            ZStack {

                CameraView(
                    cameraManager: cameraManager
                )
                .blur(
                    radius: isDatabaseOpen ? 20 : 0
                )
                .animation(
                    .easeInOut(duration: 0.25),
                    value: isDatabaseOpen
                )
                .ignoresSafeArea()

                GeometryReader { geo in
                    
                    if UIDevice.current.userInterfaceIdiom == .pad {

                        HStack {

                            VStack {

                                employeePanel
                                    .id(refreshId)

                                Spacer()
                            }
                            .padding(.top, 130)
                            .padding(.leading)

                            Spacer()
                        }
                    }

                    ForEach(
                        Array(faces.enumerated()),
                        id: \.offset
                    ) { _, face in

                        ZStack(alignment: .top) {

                            Rectangle()
                                .stroke(
                                    .green,
                                    lineWidth: 3
                                )
                                .frame(
                                    width: face.width * geo.size.width,
                                    height: face.height * geo.size.height
                                )

                            if !recognizedName.isEmpty {

                                Text(recognizedName)
                                    .font(.caption)
                                    .bold()
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        .black.opacity(0.7)
                                    )
                                    .foregroundColor(.green)
                                    .clipShape(Capsule())
                                    .offset(y: -30)
                            }
                        }
                        .position(
                            x: (1 - face.midX) * geo.size.width,
                            y: face.midY * geo.size.height
                        )
                    }

                    VStack {

                        VStack(spacing: 8) {

                            HStack {

                                Image(
                                    systemName:
                                        isCheckedInToday
                                        ? "checkmark.circle.fill"
                                        : "camera.viewfinder"
                                )

                                Text(
                                    isCheckedInToday
                                    ? "ОТМЕЧЕНО"
                                    : "МОРГНИТЕ"
                                )
                                .fontWeight(.semibold)

                                Spacer()

                                VStack(alignment: .trailing) {

                                    Text(
                                        timeFormatter.string(
                                            from: currentTime
                                        )
                                    )
                                    .font(.headline)
                                    .monospacedDigit()

                                    Text(
                                        russianDateFormatter.string(
                                            from: currentTime
                                        )
                                    )
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                }
                            }

                            Divider()

                            if recognizedName.isEmpty {

                                Text("Ожидание сотрудника")
                                    .foregroundColor(.secondary)

                            } else {

                                Text(recognizedName)
                                    .font(.headline)
                                    .foregroundColor(.green)
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: 20
                            )
                        )
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        if moyKlassState.tokenExpired {

                            HStack {

                                Image(
                                    systemName:
                                        "exclamationmark.triangle.fill"
                                )

                                Text(
                                    "Токен МойКласс истёк"
                                )

                                Spacer()
                            }
                            .padding()
                            .background(
                                Color.red.opacity(0.9)
                            )
                            .foregroundColor(.white)
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 16
                                )
                            )
                            .padding(.horizontal)
                        }

                        Spacer()
                        
                        if !registrationImages.isEmpty {

                            VStack(spacing: 10) {

                                Text(registrationHint)
                                    .font(.headline)
                                    .foregroundColor(.green)

                                ProgressView(
                                    value: Double(registrationImages.count),
                                    total: 5
                                )
                                .tint(.green)

                                Text(
                                    "Шаг \(registrationImages.count) из 5"
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 10)
                        }

                        HStack(spacing: 16) {

                            Button {

                                guard !faces.isEmpty else {

                                    showNoFaceAlert = true

                                    return
                                }

                                guard let image =
                                    cameraManager.latestFaceImage
                                else {
                                    return
                                }

                                print(
                                    "REGISTRATION FACE:",
                                    image.width,
                                    image.height
                                )

                                registrationImages.append(image)

                                switch registrationImages.count {

                                case 1:
                                    registrationHint =
                                        "Фото 1 из 5 сохранено. Поверните голову немного влево"

                                case 2:
                                    registrationHint =
                                        "Фото 2 из 5 сохранено. Поверните голову немного вправо"

                                case 3:
                                    registrationHint =
                                        "Фото 3 из 5 сохранено. Посмотрите немного вверх"

                                case 4:
                                    registrationHint =
                                        "Фото 4 из 5 сохранено. Посмотрите немного вниз"

                                case 5:
                                    registrationHint =
                                        "Все фотографии получены"
                                    showingNameDialog = true

                                default:
                                    break
                                }

                            } label: {

                                HStack {

                                    Image(
                                        systemName:
                                            registrationImages.count < 5
                                            ? "camera.fill"
                                            : "checkmark.circle.fill"
                                    )

                                    Text(
                                        registrationImages.isEmpty
                                        ? "Регистрация"
                                        : registrationImages.count < 5
                                            ? "Фото \(registrationImages.count)/5"
                                            : "Готово"
                                    )
                                    .bold()
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    .orange.opacity(0.9)
                                )
                                .foregroundColor(.white)
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 16
                                    )
                                )
                            }

                            if !registrationImages.isEmpty {

                                Button(
                                    role: .destructive
                                ) {

                                    cancelRegistration()

                                } label: {

                                    HStack {

                                        Image(
                                            systemName:
                                                "xmark.circle.fill"
                                        )

                                        Text("Отменить")
                                            .bold()
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                }
                            }

                            if UIDevice.current.userInterfaceIdiom == .phone {

                                Button {

                                    showEmployeesPanel = true

                                } label: {

                                    HStack {

                                        Image(
                                            systemName:
                                                "person.2.fill"
                                        )

                                        Text("Статус сотрудников")
                                            .bold()
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        .green.opacity(0.9)
                                    )
                                    .foregroundColor(.white)
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 16
                                        )
                                    )
                                }
                            }

                            Button {

                                showingPasswordAlert = true

                            } label: {

                                HStack {

                                    Image(
                                        systemName:
                                            "person.3.fill"
                                    )

                                    Text("Сотрудники")
                                        .bold()
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    .blue.opacity(0.9)
                                )
                                .foregroundColor(.white)
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 16
                                    )
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 30)
                    }
                }
            }
        }


        // MARK: Administrator Access

        .alert(
            "Сотрудник уже существует",
            isPresented: $showDuplicateAlert
        ) {

            Button("OK") { }

        } message: {

            Text(
                "Сотрудник с таким именем уже зарегистрирован"
            )
        }
        .alert(
            "Доступ администратора",
            isPresented: $showingPasswordAlert
        ) {

            SecureField(
                "Пароль",
                text: $enteredPassword
            )

            Button("Войти") {

                if enteredPassword == "1590" {

                    openEmployeesDatabase = true

                } else {

                    showWrongPasswordAlert = true
                }

                enteredPassword = ""
            }

            Button(
                "Закрыть",
                role: .cancel
            ) {

                enteredPassword = ""
            }

        } message: {

            Text(
                "Введите пароль администратора"
            )
        }
        .alert(
            "Лицо не найдено",
            isPresented: $showNoFaceAlert
        ) {

            Button("OK") { }

        } message: {

            Text(
                "Перед регистрацией убедитесь, что лицо находится в кадре."
            )
        }

        .alert(
            "Доступ запрещён",
            isPresented: $showWrongPasswordAlert
        ) {

            Button("OK") { }

        } message: {

            Text("Неверный пароль")
        }

        .sheet(
            isPresented: $openEmployeesDatabase,
            onDismiss: {

                isDatabaseOpen = false

                recognizedEmployee = nil
                recognizedName = ""
                
                reloadEmployees()
                
                cameraManager.start()
            }
        ) {

            NavigationStack {

                EmployeesView()
            }
            .onAppear {
                cameraManager.stop()

                isDatabaseOpen = true
            }
        }
        
        .sheet(
            isPresented: $showEmployeesPanel
        ) {

            NavigationStack {

                List {

                    ForEach(sortedEmployees) { employee in

                        HStack {

                            Circle()
                                .fill(
                                    colorFor(employee)
                                )
                                .frame(
                                    width: 14,
                                    height: 14
                                )

                            VStack(
                                alignment: .leading
                            ) {

                                Text(employee.name)

                                Text(
                                    statusText(employee)
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .navigationTitle(
                    "Сотрудники"
                )
                .toolbar {

                    ToolbarItem(
                        placement: .topBarTrailing
                    ) {

                        Button("Готово") {

                            showEmployeesPanel = false
                        }
                    }
                }
            }
        }
        
        // MARK: Name Dialog
        .alert(
            "Новый сотрудник",
            isPresented: $showingNameDialog
        ) {

            TextField(
                "Имя сотрудника",
                text: $employeeName
            )

            Button("Сохранить") {

                registerEmployee(
                    name: employeeName
                )

                employeeName = ""
            }

            Button(
                "Отмена",
                role: .cancel
            ) {
                cancelRegistration()
            }

        } message: {

            Text(
                "Введите имя сотрудника"
            )
        }

        // MARK: Pipeline

        .onAppear {
            
            func folderSize(
                _ url: URL
            ) -> Int64 {

                let files =
                    (try? FileManager.default
                        .subpathsOfDirectory(
                            atPath: url.path
                        )) ?? []

                var total: Int64 = 0

                for file in files {

                    let fileURL =
                        url.appendingPathComponent(file)

                    if let size =
                        try? fileURL
                            .resourceValues(
                                forKeys: [.fileSizeKey]
                            )
                            .fileSize {

                        total += Int64(size)
                    }
                }

                return total
            }

            let documents =
                FileManager.default.urls(
                    for: .documentDirectory,
                    in: .userDomainMask
                )[0]

            let caches =
                FileManager.default.urls(
                    for: .cachesDirectory,
                    in: .userDomainMask
                )[0]

            let library =
                caches.deletingLastPathComponent()

            let tmp =
                URL(
                    fileURLWithPath:
                        NSTemporaryDirectory()
                )

            print(
                "📁 Documents:",
                Double(folderSize(documents))
                / 1024 / 1024,
                "MB"
            )

            print(
                "📁 Caches:",
                Double(folderSize(caches))
                / 1024 / 1024,
                "MB"
            )

            print(
                "📁 Library:",
                Double(folderSize(library))
                / 1024 / 1024,
                "MB"
            )

            print(
                "📁 tmp:",
                Double(folderSize(tmp))
                / 1024 / 1024,
                "MB"
            )
            
            let tmpFiles =
                (try? FileManager.default
                    .subpathsOfDirectory(
                        atPath: tmp.path
                    )) ?? []

            for file in tmpFiles {

                let url =
                    tmp.appendingPathComponent(file)

                let size =
                    try? url.resourceValues(
                        forKeys: [.fileSizeKey]
                    ).fileSize

                let mb =
                    Double(size ?? 0)
                    / 1024
                    / 1024

                if mb > 1 {

                    print(
                        "🗂",
                        file,
                        String(
                            format: "%.2f MB",
                            mb
                        )
                    )
                }
            }

            cameraManager.onFacesDetected = {

                faces = $0
            }
            
            cameraManager.onAutoRecognizeFrame = { image in

                guard let employee =
                    recognizer.recognize(
                        image: image
                    )
                else {

                    DispatchQueue.main.async {

                        recognizedEmployee = nil
                        recognizedName = ""
                    }

                    return
                }

                DispatchQueue.main.async {

                    guard let actualEmployee =
                        EmployeeStore.shared
                        .load()
                        .first(where: {
                            $0.id == employee.id
                        })
                    else {
                        return
                    }

                    recognizedEmployee =
                        actualEmployee

                    if actualEmployee.hasAttendanceToday() {

                        recognizedName =
                            "\(actualEmployee.name) ✓ Отмечен(-а)"

                    } else {

                        recognizedName =
                            "\(actualEmployee.name) • Моргните для подтверждения"
                    }
                }
            }

            cameraManager.onLandmarksDetected = {

                observations in

                self.observations =
                    observations

                guard let first =
                    observations.first
                else {
                    return
                }

                livenessDetector.process(
                    first
                )
            }

            livenessDetector.onBlinkDetected = {

                DispatchQueue.main.async {

                    guard let employee =
                        recognizedEmployee
                    else {
                        return
                    }

                    if employee.hasAttendanceToday() {

                        recognizedName =
                            "\(employee.name) ✓ Отмечен(-а)"

                        return
                    }

                    EmployeeStore.shared
                        .markAttendance(
                            employeeId: employee.id
                        )
                    if
                        recognizer.lastRecognizedEmployeeId == employee.id,
                        let embedding =
                            recognizer.lastRecognizedEmbedding {

                        EmployeeStore.shared
                            .updateAdaptiveEmbedding(
                                employeeId: employee.id,
                                embedding: embedding
                            )

                        recognizer
                            .updateAdaptiveEmbedding(
                                employeeId: employee.id,
                                embedding: embedding
                            )
                    }
                    reloadEmployees()
                    
                    if let updatedEmployee =
                        EmployeeStore.shared
                        .load()
                        .first(where: {
                            $0.id == employee.id
                        }) {

                        recognizedEmployee =
                            updatedEmployee
                    }

                    recognizedName =
                        "\(employee.name) ✓ Отмечен(-а)"

                    blinkDebug = true

                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.5
                    ) {

                        blinkDebug = false
                    }
                }
            }
            
            employees =
                EmployeeStore.shared.load()
            
            recognizer.reloadCache()
            
            NotificationCenter.default
                .addObserver(
                    forName: .employeeDatabaseChanged,
                    object: nil,
                    queue: .main
                ) { _ in

                    recognizer.reloadCache()
                }
            
            MoyKlassService
                .shared
                .getToken { success in

                    guard success else {
                        return
                    }

                    MoyKlassService
                        .shared
                        .loadTodaySchedules {

                            _ in

                            DispatchQueue.main.async {

                                refreshId = UUID()
                            }
                        }
                }

            DailyScheduleUpdater
                .shared
                .start()

        }
        
        .onReceive(timer) { value in

            currentTime = value
        }
        
        .alert(
            "Отменить регистрацию?",
            isPresented: $showCancelRegistrationAlert
        ) {

            Button(
                "Да",
                role: .destructive
            ) {

                cancelRegistration()
            }

            Button(
                "Нет",
                role: .cancel
            ) { }

        } message: {

            Text(
                "Все сделанные фотографии будут удалены."
            )
        }
    }
    
    // MARK: Register

    private func registerEmployee(
        name: String
    ) {
        
        print(
            "REGISTRATION IMAGE:",
            registrationImages.first?.width ?? 0,
            registrationImages.first?.height ?? 0
        )

        guard registrationImages.count == 5
        else {
            return
        }

        let trimmed =
            name.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !trimmed.isEmpty else {
            return
        }
        
        var employees =
            EmployeeStore.shared.load()

        if employees.contains(
            where: {
                NameMatcher.matches(
                    employeeName: $0.name,
                    tutorName: trimmed
                )
            }
        ) {
            showDuplicateAlert = true
            cancelRegistration()
            return
        }

        let id = UUID()

        var imagePaths: [String] = []

        for image in registrationImages {

            if let path =
                ImageStorage.shared.save(
                    image: image,
                    employeeId: UUID()
                ) {

                imagePaths.append(path)
            }
        }

        guard imagePaths.count == 5
        else {
            return
        }


        employees.append(

            Employee(
                id: id,
                name: trimmed,
                imagePaths: imagePaths,
                attendances: []
            )
        )

        EmployeeStore.shared.save(
            employees
        )

        NotificationCenter.default.post(
            name: .employeeDatabaseChanged,
            object: nil
        )

        reloadEmployees()

        registrationImages.removeAll()

        registrationStep = 0

        registrationHint =
            "Смотрите прямо в камеру"

        employeeName = ""

    }
    
    private func colorFor(
        _ employee: Employee
    ) -> Color {

        switch
            AttendanceAnalyzer
            .shared
            .liveStatus(
                employee: employee
            ) {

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
    
    private func statusText(
        _ employee: Employee
    ) -> String {

        switch
            AttendanceAnalyzer
            .shared
            .liveStatus(
                employee: employee
            ) {

        case .checkedIn:

            return "На месте"

        case .waiting:

            return "Ожидается"

        case .offDuty:

            return "Не работает"
            
        case .finished:

            return "Закончил(-а) смену"
        }
    }
    
    private var employeePanel: some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            Text("Сотрудники")
                .font(.headline)

            Divider()

            ScrollView {

                LazyVStack(
                    spacing: 10
                ) {

                    ForEach(sortedEmployees) { employee in

                        HStack {

                            Circle()
                                .fill(
                                    colorFor(employee)
                                )
                                .frame(
                                    width: 14,
                                    height: 14
                                )

                            VStack(
                                alignment: .leading
                            ) {

                                Text(employee.name)
                                    .font(.headline)

                                Text(
                                    statusText(
                                        employee
                                    )
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }

                            Spacer()
                        }
                    }
                }
            }
        }
        .padding()
        .frame(
            width: 300,
            height: 350
        )
        .background(.ultraThinMaterial)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20
            )
        )
    }
    
    private func cancelRegistration() {

        registrationImages.removeAll()

        registrationStep = 0

        registrationHint =
            "Смотрите прямо в камеру"

        employeeName = ""

        showingNameDialog = false
    }
    

}
