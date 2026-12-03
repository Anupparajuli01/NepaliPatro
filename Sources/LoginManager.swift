import Foundation
import ServiceManagement

enum LoginManager {

    static var isEnabled: Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return false
    }

    static func toggle() throws {

        if #available(macOS 13.0, *) {

            if isEnabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }

        } else {
            throw NSError(
                domain: "NepaliPatro",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                    "Launch at Login requires macOS 13 or later."
                ]
            )
        }
    }
}
