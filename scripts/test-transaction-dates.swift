// Compiled together with MyExpenses/TransactionDates.swift:
//   swiftc MyExpenses/TransactionDates.swift scripts/test-transaction-dates.swift -o /tmp/t && /tmp/t
import Foundation

@main struct TransactionDatesChecks {
    static func main() {
        var failures = 0
        func check(_ condition: Bool, _ message: String) {
            if condition { print("PASS  \(message)") } else { failures += 1; print("FAIL  \(message)") }
        }

        let day = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 23))!
        check(TransactionDates.storage.string(from: day) == "12/23/2026", "dates are stored in ASCII Gregorian form")
        check(TransactionDates.storage.date(from: "12/23/2026") == day, "a stored date reads back as the same day")

        // Region, its calendar, and what earlier versions saved there.
        let regions: [(String, Calendar.Identifier, String)] = [
            ("en_AU", .gregorian, "12/23/2026"),
            ("th_TH", .buddhist, "12/23/2569"),
            ("ja_JP", .japanese, "12/23/0008"),
            ("ar_EG", .gregorian, "\u{0661}\u{0662}/\u{0662}\u{0663}/\u{0662}\u{0660}\u{0662}\u{0666}"),
        ]
        for (region, identifier, saved) in regions {
            let legacy = TransactionDates.legacy(locale: Locale(identifier: region), calendar: Calendar(identifier: identifier))
            check(legacy.string(from: day) == saved, "\(region) used to save \(saved) (got \(legacy.string(from: day)))")
            check(TransactionDates.migrated(saved, from: legacy) == "12/23/2026", "\(region) dates migrate to the same day")
        }

        let thai = TransactionDates.legacy(locale: Locale(identifier: "th_TH"), calendar: Calendar(identifier: .buddhist))
        check(TransactionDates.migrated("not a date", from: thai) == "not a date", "unreadable text is left as it was")

        if failures > 0 { print("\(failures) failed"); exit(1) }
        print("all passed")
    }
}
