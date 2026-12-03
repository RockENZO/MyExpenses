//
//  TransactionListViewModel.swift
//  MyExpenses
//
//  Created by Rock on 9/23/2024.
//

import Foundation
import Collections

typealias TransactionGroup = OrderedDictionary<String, [Transaction]>
typealias TransactionPrefixSum = [(String, Double)]

final class TransactionListViewModel: ObservableObject {
    @Published var transactions: [Transaction] = [] {
        didSet {
            saveTransactions()
        }
    }
    
    // Transactions live only on this device. The app used to download sample
    // data on every launch, which replaced anything saved here; that endpoint
    // now returns 404, so a fresh install simply starts empty.
    init() {
        loadTransactions()
    }
    
    /// An ID no existing transaction uses.
    func nextTransactionID() -> Int {
        ExpenseSummary.nextID(after: transactions.map(\.id))
    }
    
    /// Adds `transaction` under its own date. The list stays newest first, so a
    /// backdated expense is not shown as the most recent one.
    func addTransaction(_ transaction: Transaction) {
        transactions = Self.newestFirst(transactions + [transaction])
    }
    
    /// Removes the transaction with `id`. The change is saved immediately and
    /// cannot be undone.
    func deleteTransaction(id: Int) {
        transactions.removeAll { $0.id == id }
    }
    
    private static func newestFirst(_ transactions: [Transaction]) -> [Transaction] {
        ExpenseSummary.newestFirst(transactions, date: \.dateParsed, id: \.id)
    }
    
    func saveTransactions() {
        if let encoded = try? JSONEncoder().encode(transactions) {
            UserDefaults.standard.set(encoded, forKey: "transactions")
        }
    }
    
    func loadTransactions() {
        if let savedTransactions = UserDefaults.standard.data(forKey: "transactions"),
           let decodedTransactions = try? JSONDecoder().decode([Transaction].self, from: savedTransactions) {
            // Data saved by earlier versions is in insertion order.
            transactions = Self.newestFirst(decodedTransactions)
        }
    }
    
    func groupTransactionsByMonth() -> TransactionGroup {
        guard !transactions.isEmpty else { return [:] }
        let groupedTransactions = TransactionGroup(grouping: transactions){ $0.month }
        return groupedTransactions
    }
    
    /// Running expense total for each day of the current month up to today.
    func accumulateTransactions(today: Date = Date()) -> TransactionPrefixSum {
        guard !transactions.isEmpty else { return [] }
        let expenses = transactions
            .filter(\.isExpense)
            .map { (date: $0.dateParsed, amount: -$0.signedAmount) }
        return ExpenseSummary.cumulativeDailyExpenses(expenses, through: today)
            .map { ($0.day.formatted(), $0.total) }
    }
}
