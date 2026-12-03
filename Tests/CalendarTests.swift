import Foundation

@main
struct CalendarTests {

    static func main() throws {

        let engine = try NepaliCalendar()

        var passed = 0
        var failed = 0

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Asia/Kathmandu")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        func test(
            _ gregorian: String,
            _ year: Int,
            _ month: Int,
            _ day: Int
        ) {

            guard let date = formatter.date(from: gregorian) else {
                print("Invalid test date: \(gregorian)")
                failed += 1
                return
            }

            do {
                let result = try engine.convert(date)

                let expected = "\(year)-\(month)-\(day)"
                let actual = "\(result.year)-\(result.month)-\(result.day)"

                if expected == actual {
                    print("PASS | \(gregorian) -> \(actual)")
                    passed += 1
                } else {
                    print("FAIL | \(gregorian)")
                    print("       Expected: \(expected)")
                    print("       Actual:   \(actual)")
                    failed += 1
                }

            } catch {
                print("FAIL | \(gregorian): \(error)")
                failed += 1
            }
        }

        print("\n===== NEPALI CALENDAR TESTS =====\n")

        // Calendar epoch
        test("1943-04-14 12:00:00", 2000, 1, 1)

        // Nepali New Year
        test("2023-04-14 12:00:00", 2080, 1, 1)
        test("2024-04-13 12:00:00", 2081, 1, 1)
        test("2025-04-14 12:00:00", 2082, 1, 1)
        test("2026-04-14 12:00:00", 2083, 1, 1)

        // Current date
        test("2026-12-03 12:00:00", 2083, 8, 17)

        // Midnight rollover in Nepal
        test("2026-12-03 23:59:59", 2083, 8, 17)
        test("2026-12-04 00:00:00", 2083, 8, 18)


        // Independently verified month boundaries
        test("2026-05-14 23:59:59", 2083, 1, 31)
        test("2026-05-15 00:00:00", 2083, 2, 1)

        test("2026-06-14 23:59:59", 2083, 2, 31)
        test("2026-06-15 00:00:00", 2083, 3, 1)

        test("2026-07-16 23:59:59", 2083, 3, 32)
        test("2026-07-17 00:00:00", 2083, 4, 1)

        test("2026-08-16 23:59:59", 2083, 4, 31)
        test("2026-08-17 00:00:00", 2083, 5, 1)

        test("2026-09-16 23:59:59", 2083, 5, 31)
        test("2026-09-17 00:00:00", 2083, 6, 1)

        test("2026-10-17 23:59:59", 2083, 6, 31)
        test("2026-10-18 00:00:00", 2083, 7, 1)

        test("2026-11-16 23:59:59", 2083, 7, 30)
        test("2026-11-17 00:00:00", 2083, 8, 1)

        test("2026-12-15 23:59:59", 2083, 8, 29)
        test("2026-12-16 00:00:00", 2083, 9, 1)

        test("2027-01-14 23:59:59", 2083, 9, 30)
        test("2027-01-15 00:00:00", 2083, 10, 1)

        test("2027-02-12 23:59:59", 2083, 10, 29)
        test("2027-02-13 00:00:00", 2083, 11, 1)

        test("2027-03-14 23:59:59", 2083, 11, 30)
        test("2027-03-15 00:00:00", 2083, 12, 1)

        test("2027-04-13 23:59:59", 2083, 12, 30)
        test("2027-04-14 00:00:00", 2084, 1, 1)

        // Current live date
        print("\n===== LIVE DATE =====\n")

        let now = Date()
        let today = try engine.convert(now)

        print("Nepal time: \(formatter.string(from: now))")
        print("BS year: \(today.year)")
        print("BS month: \(today.month)")
        print("BS day: \(today.day)")
        print("Weekday: \(today.weekdayName)")

        print("\n===== TEST SUMMARY =====\n")
        print("Passed: \(passed)")
        print("Failed: \(failed)")
        print("Total:  \(passed + failed)")

        if failed > 0 {
            exit(1)
        }
    }
}
