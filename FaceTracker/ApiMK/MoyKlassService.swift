import Foundation

final class MoyKlassService {

    static let shared =
        MoyKlassService()

    private init() {

        getToken { success in

            print(
                "🚀 Initial token:",
                success
            )
        }
    }
    
    private var token: String?

    private var headers: [String: String] {

        [
            "x-access-token":
                token ?? ""
        ]
    }

    func loadTodaySchedules(
        completion: @escaping (
            [TutorSchedule]
        ) -> Void
    ) {

        loadManagers { managers in

            self.loadLessons { lessons in

                var schedules:
                    [TutorSchedule] = []

                for manager in managers {

                    let teacherLessons =
                        lessons
                        .filter {

                            $0.teacherIds
                            .contains(
                                manager.id
                            )
                        }
                        .sorted {

                            $0.beginTime
                            <
                            $1.beginTime
                        }

                    guard let first =
                        teacherLessons.first
                    else {
                        continue
                    }

                    let last =
                        teacherLessons.last

                    schedules.append(

                        TutorSchedule(
                            teacherId:
                                manager.id,
                            name:
                                manager.name,
                            firstLesson:
                                first.beginTime,
                            lastLesson:
                                last?.endTime,
                            lessonsCount:
                                teacherLessons.count
                        )
                    )
                }

                TutorScheduleStore
                    .shared
                    .save(schedules)

                DispatchQueue.main.async {

                    completion(
                        schedules
                    )
                }
            }
        }
    }

    // MARK: Managers

    private func loadManagers(
        completion: @escaping (
            [MKManager]
        ) -> Void
    ) {

        guard let url =
            URL(
                string:
                    "https://api.moyklass.com/v1/company/managers"
            )
        else {

            completion([])
            return
        }

        var request =
            URLRequest(url: url)

        headers.forEach {

            request.setValue(
                $1,
                forHTTPHeaderField: $0
            )
        }

        URLSession.shared
            .dataTask(
                with: request
            ) { data, _, _ in

                guard let data else {

                    completion([])
                    return
                }

                
                if let json =
                    String(
                        data: data,
                        encoding: .utf8
                    ) {

                    if json.contains("Unauthorized")
                        || json.contains("\"code\":401")
                        || json.contains("\"success\":false") {

                        print(
                            "⚠️ TOKEN EXPIRED RESPONSE:"
                        )

                        //print(json)

                        DispatchQueue.main.async {

                            MoyKlassState
                                .shared
                                .tokenExpired = true
                        }

                        completion([])
                        return
                    }
                }

                let result =
                    try?
                    JSONDecoder()
                    .decode(
                        [MKManager].self,
                        from: data
                    )
                
                print("Managers loaded:", result?.count ?? 0)
                
                DispatchQueue.main.async {

                    MoyKlassState
                        .shared
                        .tokenExpired = false
                }

                completion(
                    result ?? []
                )
            }
            .resume()
    }

    // MARK: Lessons

    private func loadLessons(
        completion: @escaping (
            [MKLesson]
        ) -> Void
    ) {

        let formatter =
            DateFormatter()

        formatter.dateFormat =
            "yyyy-MM-dd"

        let today =
            formatter.string(
                from: Date()
            )

        guard var components =
            URLComponents(
                string:
                    "https://api.moyklass.com/v1/company/lessons"
            )
        else {

            completion([])
            return
        }

        components.queryItems = [

            URLQueryItem(
                name: "date",
                value: today
            )
        ]

        guard let url =
            components.url
        else {

            completion([])
            return
        }

        var request =
            URLRequest(url: url)

        headers.forEach {

            request.setValue(
                $1,
                forHTTPHeaderField: $0
            )
        }

        URLSession.shared
            .dataTask(
                with: request
            ) { data, _, _ in

                guard let data else {

                    completion([])
                    return
                }

                do {

                    let json =
                        try JSONSerialization
                        .jsonObject(
                            with: data
                        ) as? [String: Any]

                    guard let lessonsArray =
                        json?["lessons"]
                        as? [[String: Any]]
                    else {

                        completion([])
                        return
                    }

                    let lessonData =
                        try JSONSerialization
                        .data(
                            withJSONObject:
                                lessonsArray
                        )

                    let lessons =
                        try JSONDecoder()
                        .decode(
                            [MKLesson].self,
                            from: lessonData
                        )

                    completion(
                        lessons
                    )

                } catch {

                    print(
                        "MK decode error:",
                        error
                    )

                    completion([])
                }
            }
            .resume()
    }
    
    func getToken(
        completion: @escaping (Bool) -> Void
    ) {
        
        

        guard let url =
            URL(
                string:
                "https://api.moyklass.com/v1/company/auth/getToken"
            )
        else {

            completion(false)
            return
        }

        var request =
            URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField:
                "Content-Type"
        )

        request.httpBody =
            try? JSONSerialization.data(
                withJSONObject: [
                    "apiKey":
                        MoyKlassSettings.apiKey
                ]
            )

        URLSession.shared
            .dataTask(with: request) {

                data,
                _,
                _ in

                guard let data else {

                    completion(false)
                    return
                }

                if let response =
                    String(
                        data: data,
                        encoding: .utf8
                    ) {

//                    print(
//                        "TOKEN RESPONSE:",
//                        response
//                    )
                }

                guard
                    let json =
                        try? JSONSerialization
                        .jsonObject(
                            with: data
                        ) as? [String: Any],
                    let token =
                        json["accessToken"]
                        as? String
                else {

                    completion(false)
                    return
                }

                self.token = token

                print("✅ Token received")

                completion(true)

            }
            .resume()
    }
}
