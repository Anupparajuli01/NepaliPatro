import Foundation

final class DisplayPreferences {

    private let defaults = UserDefaults.standard

    init() {
        defaults.register(defaults: [
            "showTime": true,
            "showDockIcon": false,
            "use24Hour": false,
            "showWeekday": true,
            "showMonthDate": true,
            "showYear": true,
            "nepaliNumerals": true
        ])
    }

    var showDockIcon: Bool {
        get { defaults.bool(forKey: "showDockIcon") }
        set { defaults.set(newValue, forKey: "showDockIcon") }
    }

    var showTime: Bool {
        get { defaults.bool(forKey: "showTime") }
        set { defaults.set(newValue, forKey: "showTime") }
    }

    var use24Hour: Bool {
        get { defaults.bool(forKey: "use24Hour") }
        set { defaults.set(newValue, forKey: "use24Hour") }
    }

    var showWeekday: Bool {
        get { defaults.bool(forKey: "showWeekday") }
        set { defaults.set(newValue, forKey: "showWeekday") }
    }

    var showMonthDate: Bool {
        get { defaults.bool(forKey: "showMonthDate") }
        set { defaults.set(newValue, forKey: "showMonthDate") }
    }

    var showYear: Bool {
        get { defaults.bool(forKey: "showYear") }
        set { defaults.set(newValue, forKey: "showYear") }
    }

    var nepaliNumerals: Bool {
        get { defaults.bool(forKey: "nepaliNumerals") }
        set { defaults.set(newValue, forKey: "nepaliNumerals") }
    }

    func formatDigits(_ text: String) -> String {

        guard nepaliNumerals else {
            return text
        }

        return text.map { character in
            if let number = character.wholeNumberValue {
                return NepaliDate.digits(number)
            }
            return String(character)
        }.joined()
    }

    func timeOnly() {
        showTime = true
        showWeekday = false
        showMonthDate = false
        showYear = false
    }

    func fullDisplay() {
        showTime = true
        showWeekday = true
        showMonthDate = true
        showYear = true
    }
}
