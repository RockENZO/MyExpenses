//
//  ExpenseSummary.swift
//  MyExpenses
//
//  Foundation-only rules behind the overview chart, transaction order and
//  new transaction IDs.
//  scripts/test-expense-summary.swift compiles this file on its own, so it
//  must not import SwiftUI or any package.
//

import Foundation

enum ExpenseSummary {
    /// Running total of expenses for each day from the first day of `today`'s
    /// month through `today`, inclusive.
    ///
    /// Days come from `calendar`, not fixed 24-hour steps, so a month with a
    /// daylight-saving change still has exactly one point per calendar day.
    /// Expenses outside that range are ignored. Amounts are positive spend.
    static func cumulativeDailyExpenses(
        _ expenses: [(date: Date, amount: Double)],
        through today: Date,
        calendar: Calendar = .current
    ) -> [(day: Date, total: Double)] {
        guard let month = calendar.dateInterval(of: .month, for: today) else { return [] }
        let lastDay = calendar.startOfDay(for: today)

        var spentByDay: [Date: Double] = [:]
        for expense in expenses {
            let day = calendar.startOfDay(for: expense.date)
            guard day >= month.start, day <= lastDay else { continue }
            spentByDay[day, default: 0] += expense.amount
        }

        var points: [(day: Date, total: Double)] = []
        var total = 0.0
        var day = month.start
        while day <= lastDay {
            total = ((total + spentByDay[day, default: 0]) * 100).rounded() / 100
            points.append((day, total))
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return points
    }

    /// An ID no existing transaction uses. Counting transactions is not enough:
    /// IDs from earlier data need not be 1...n.
    static func nextID(after ids: [Int]) -> Int {
        (ids.max() ?? 0) + 1
    }

    /// `items` ordered newest first: the later date first and, on the same
    /// date, the higher ID first. IDs only grow, so a same-day entry added
    /// later comes first. The order does not depend on the order of `items`,
    /// so a backdated expense lands under its own date and month instead of
    /// at the top of the list.
    static func newestFirst<Item>(
        _ items: [Item],
        date: (Item) -> Date,
        id: (Item) -> Int
    ) -> [Item] {
        // Read each key once: a date that fails to parse falls back to "now",
        // which would change between comparisons inside the sort.
        items
            .map { (item: $0, date: date($0), id: id($0)) }
            .sorted { $0.date != $1.date ? $0.date > $1.date : $0.id > $1.id }
            .map(\.item)
    }
}
