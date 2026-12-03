import Foundation

struct NepaliDate {

    let year: Int
    let month: Int
    let day: Int
    let weekday: Int

    static let months = [
        "वैशाख", "जेठ", "असार",
        "साउन", "भदौ", "असोज",
        "कार्तिक", "मंसिर", "पुष",
        "माघ", "फागुन", "चैत"
    ]

    static let weekdays = [
        "आइतबार", "सोमबार", "मंगलबार",
        "बुधबार", "बिहीबार", "शुक्रबार",
        "शनिबार"
    ]

    static func digits(_ number: Int) -> String {

        let devanagari = Array("०१२३४५६७८९")

        return String(number).map { character in
            if let n = character.wholeNumberValue,
               n >= 0 && n <= 9 {
                return String(devanagari[n])
            }

            return String(character)
        }.joined()
    }

    var weekdayName: String {
        Self.weekdays[weekday - 1]
    }

    var shortDate: String {
        "\(Self.months[month - 1]) \(Self.digits(day))"
    }

    var fullDate: String {
        "\(shortDate), \(Self.digits(year))"
    }

    var display: String {
        "\(weekdayName), \(fullDate)"
    }
}

enum CalendarError: LocalizedError {

    case invalidDataset
    case unsupportedDate

    var errorDescription: String? {
        switch self {
        case .invalidDataset:
            return "Invalid Bikram Sambat calendar dataset."
        case .unsupportedDate:
            return "Date is outside the supported calendar range."
        }
    }
}

struct NepaliCalendar {

    static let nepalZone =
        TimeZone(identifier: "Asia/Kathmandu")!

    static var civilCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    static var nepalCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = nepalZone
        return calendar
    }

    let years: [String: [Int]]

    let epoch: Date

    init() throws {

        let executable = URL(
            fileURLWithPath: CommandLine.arguments[0]
        ).standardizedFileURL

        let resource = executable
            .deletingLastPathComponent()
            .appendingPathComponent("Resources")
            .appendingPathComponent("bs_calendar.json")

        let bundledResource = Bundle.main.url(
            forResource: "bs_calendar",
            withExtension: "json"
        )

        let data = try Data(
            contentsOf: bundledResource ?? resource
        )

        let decodedYears = try JSONDecoder().decode(
            [String: [Int]].self,
            from: data
        )

        guard decodedYears.count == 91,
              (2000...2090).allSatisfy({ year in
                  guard let months = decodedYears[String(year)] else {
                      return false
                  }
                  return months.count == 12 &&
                      months.allSatisfy { (29...32).contains($0) }
              }),
              decodedYears.values.flatMap({ $0 }).reduce(0, +) == 33238
        else {
            throw CalendarError.invalidDataset
        }

        years = decodedYears

        epoch = Self.civilCalendar.date(
            from: DateComponents(
                year: 1943,
                month: 4,
                day: 14
            )
        )!
    }

    func convert(_ date: Date) throws -> NepaliDate {

        let components = Self.nepalCalendar.dateComponents(
            [.year, .month, .day],
            from: date
        )

        let civilDate = Self.civilCalendar.date(
            from: components
        )!

        return try convertCivilDate(civilDate)
    }

    func convertCivilDate(_ date: Date) throws -> NepaliDate {

        let calendar = Self.civilCalendar
        let dayStart = calendar.startOfDay(for: date)

        var remaining = calendar.dateComponents(
            [.day],
            from: epoch,
            to: dayStart
        ).day!

        guard remaining >= 0 else {
            throw CalendarError.unsupportedDate
        }

        for year in 2000...2090 {

            guard let months = years[String(year)] else {
                throw CalendarError.invalidDataset
            }

            let yearLength = months.reduce(0, +)

            if remaining >= yearLength {
                remaining -= yearLength
                continue
            }

            for (index, monthLength) in months.enumerated() {

                if remaining >= monthLength {
                    remaining -= monthLength
                    continue
                }

                return NepaliDate(
                    year: year,
                    month: index + 1,
                    day: remaining + 1,
                    weekday: calendar.component(
                        .weekday,
                        from: dayStart
                    )
                )
            }
        }

        throw CalendarError.unsupportedDate
    }
}
