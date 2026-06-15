import Foundation
import Combine

final class MoyKlassState: ObservableObject {

    static let shared =
        MoyKlassState()

    private init() { }

    @Published
    var tokenExpired = false
}
