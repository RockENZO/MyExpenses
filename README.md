# MyExpenses

A SwiftUI iPhone app for tracking personal expenses. Expenses are stored on the device.

- **Overview chart:** a running total of this month's spending, one point per calendar day through today. Amounts are shown in AUD.
- **Recent transactions:** the five newest transactions by date, with a "See All" list grouped by month, newest first. A backdated expense is listed under its own date.
- **Delete:** in "See All", swipe a transaction left and tap Delete. Deleting is saved immediately and cannot be undone.
- **Add expense:** merchant, amount, date, category and debit/credit. The amount uses your region's decimal separator, such as `12.50` or `12,50`. Save stays off until it is above zero with at most two decimals. New entries are saved to `UserDefaults`.

There is no account, sync or network access. A fresh install starts empty.

## Build

Requires Xcode 16 or later. The app targets iOS 18.

1. Open `MyExpenses.xcodeproj`. Xcode resolves the Swift packages: swift-collections, ChartView and SwiftUIFontIcon.
2. Run the `MyExpenses` scheme on an iOS 18 simulator or device.

The chart, ordering, ID and amount rules are in `MyExpenses/ExpenseSummary.swift`, which needs only Foundation. To test them without Xcode:

```sh
swiftc MyExpenses/ExpenseSummary.swift scripts/test-expense-summary.swift -o /tmp/test-expense-summary
/tmp/test-expense-summary
```

CI (`.github/workflows/ios-build.yml`) runs that test and an unsigned simulator build on macOS.

## Limitations

- No editing of transactions, no undo after deleting, and no export or backup.
- Data lives only in this device's `UserDefaults`. Deleting the app deletes it.
