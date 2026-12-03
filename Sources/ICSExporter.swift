import Foundation

struct ICSExporter {

    // Fold lines at 75 UTF-8 octets without splitting
    // individual Unicode characters.

    static func fold(_ line: String) -> String {

        var result = ""
        var count = 0

        for scalar in line.unicodeScalars {

            let character = String(scalar)
            let length = character.utf8.count

            if count + length > 75 {
                result += "\r\n "
                count = 1
            }

            result += character
            count += length
        }

        return result
    }

    static func generate(
        engine: NepaliCalendar,
        startYear: Int,
        endYear: Int
    ) throws -> String {

        let calendar = NepaliCalendar.civilCalendar

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyyMMdd"

        let timestamp = DateFormatter()
        timestamp.locale = Locale(identifier: "en_US_POSIX")
        timestamp.calendar = calendar
        timestamp.timeZone = calendar.timeZone
        timestamp.dateFormat = "yyyyMMdd'T'HHmmss'Z'"

        let stamp = timestamp.string(from: Date())

        var current = calendar.date(
            from: DateComponents(
                year: startYear,
                month: 1,
                day: 1
            )
        )!

        let end = calendar.date(
            from: DateComponents(
                year: endYear + 1,
                month: 1,
                day: 1
            )
        )!

        var lines = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//NepaliPatro//Bikram Sambat//EN",
            "CALSCALE:GREGORIAN",
            "METHOD:PUBLISH",
            "X-WR-CALNAME:नेपाली पात्रो",
            "X-WR-TIMEZONE:Asia/Kathmandu"
        ]

        while current < end {

            let nepali = try engine.convertCivilDate(current)

            let next = calendar.date(
                byAdding: .day,
                value: 1,
                to: current
            )!

            let startDate = formatter.string(from: current)
            let endDate = formatter.string(from: next)

            lines += [
                "BEGIN:VEVENT",
                "UID:bs-\(startDate)@nepalipatro.local",
                "DTSTAMP:\(stamp)",
                "DTSTART;VALUE=DATE:\(startDate)",
                "DTEND;VALUE=DATE:\(endDate)",
                "SUMMARY:\(nepali.display.replacingOccurrences(of: ",", with: "\\,"))",
                "TRANSP:TRANSPARENT",
                "STATUS:CONFIRMED",
                "END:VEVENT"
            ]

            current = next
        }

        lines.append("END:VCALENDAR")

        return lines.map { fold($0) }
            .joined(separator: "\r\n") + "\r\n"
    }
}
