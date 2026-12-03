// Compiled together with MyExpenses/ExpenseSummary.swift:
//   swiftc MyExpenses/ExpenseSummary.swift scripts/test-expense-summary.swift -o /tmp/t && /tmp/t
import Foundation

@main struct ExpenseSummaryChecks {
    static func main() {
        var failures = 0
        func check(_ condition: Bool, _ message: String) {
            if condition { print("PASS  \(message)") } else { failures += 1; print("FAIL  \(message)") }
        }

        var adelaide = Calendar(identifier: .gregorian)
        adelaide.timeZone = TimeZone(identifier: "Australia/Adelaide")!

        func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
            adelaide.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
        }

        // Adelaide starts daylight saving on 2026-10-04. Fixed 86,400-second steps
        // from midnight land at 23:00 after that, so no expense matched a day.
        let october = ExpenseSummary.cumulativeDailyExpenses(
            [(at(2026, 10, 2), 10), (at(2026, 10, 5, 0), 5), (at(2026, 10, 5, 23), 2.5), (at(2026, 10, 9), 1)],
            through: at(2026, 10, 7), calendar: adelaide)
        check(october.count == 7, "one point per calendar day across the DST change (got \(october.count))")
        check(october.allSatisfy { adelaide.component(.hour, from: $0.day) == 0 }, "every point is a local midnight")
        check(october.map(\.total) == [0, 10, 10, 10, 17.5, 17.5, 17.5], "running total \(october.map(\.total))")

        let today = ExpenseSummary.cumulativeDailyExpenses(
            [(at(2026, 12, 1, 9), 4.2), (at(2026, 11, 30), 99)], through: at(2026, 12, 1, 15), calendar: adelaide)
        check(today.count == 1 && today[0].total == 4.2, "today's spending counts; last month's does not")

        let rounding = ExpenseSummary.cumulativeDailyExpenses(
            [(at(2026, 3, 1), 0.1), (at(2026, 3, 1), 0.2)], through: at(2026, 3, 1), calendar: adelaide)
        check(rounding.last?.total == 0.3, "totals are rounded to cents")

        check(ExpenseSummary.cumulativeDailyExpenses([], through: at(2026, 2, 3), calendar: adelaide).map(\.total) == [0, 0, 0],
              "no expenses gives a flat line from the 1st")

        check(ExpenseSummary.nextID(after: []) == 1, "first ID is 1")
        check(ExpenseSummary.nextID(after: [1, 5, 2]) == 6, "next ID is above every existing ID, not count + 1")

        // Backdated and same-day entries: (id, date). The list used to show
        // insertion order, so a backdated expense sat at the top of "Recent".
        let entries = [(4, at(2026, 11, 3)), (1, at(2026, 12, 1)), (3, at(2026, 12, 1)), (2, at(2026, 11, 28))]
        let ordered = ExpenseSummary.newestFirst(entries, date: { $0.1 }, id: { $0.0 }).map { $0.0 }
        check(ordered == [3, 1, 2, 4], "newest date first, later ID first on the same day (got \(ordered))")
        check(ExpenseSummary.newestFirst(Array(entries.reversed()), date: { $0.1 }, id: { $0.0 }).map { $0.0 } == ordered,
              "order does not depend on insertion order")
        check(ExpenseSummary.newestFirst([(Int, Date)](), date: { $0.1 }, id: { $0.0 }).isEmpty, "no entries gives an empty list")

        if failures > 0 { print("\(failures) failed"); exit(1) }
        print("all passed")
    }
}
