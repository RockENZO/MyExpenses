//
//  TransactionDates.swift
//  MyExpenses
//
//  How a transaction's date is written to storage. Foundation only:
//  scripts/test-transaction-dates.swift compiles this file on its own.
//

import Foundation

enum TransactionDates {
    /// Month/day/year in ASCII digits and the Gregorian calendar, whatever the
    /// phone's region. Only for storage; views format dates for the user.
    static let storage: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "MM/dd/yyyy"
        return formatter
    }()

    /// The formatter earlier versions stored dates with. It followed the phone's
    /// region, so 23 December 2026 was saved as 12/23/2569 in Thailand, and
    /// changing region moved saved expenses by centuries or to today.
    static func legacy(locale: Locale = .current, calendar: Calendar = .current) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.dateFormat = "MM/dd/yyyy"
        return formatter
    }

    /// `text`, saved by an earlier version, rewritten in the storage format as
    /// the same day that version showed. Text it could not read is unchanged.
    static func migrated(_ text: String, from legacy: DateFormatter) -> String {
        legacy.date(from: text).map(storage.string(from:)) ?? text
    }
}
