//
//  AddExpenseView.swift
//  MyExpenses
//
//  Created by Rock on 9/24/2024.
//

//
//  AddExpenseView.swift
//  MyExpenses
//
//  Created by Rock on 9/24/2024.
//

import SwiftUI

struct AddExpenseView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var transactionListVM: TransactionListViewModel
    
    @State private var merchant: String = ""
    @State private var amount: String = ""
    @State private var category: Category = Category.categories.first!
    @State private var date: Date = Date()
    @State private var type: TransactionType = .debit
    
    private var parsedAmount: Double? {
        ExpenseSummary.amount(from: amount)
    }

    /// Explains the disabled Save button once something unusable is typed.
    private var showsAmountHint: Bool {
        parsedAmount == nil && !amount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Merchant", text: $merchant)
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Category", selection: $category) {
                        ForEach(Category.categories) { category in
                            Text(category.name).tag(category)
                        }
                    }
                    Picker("Type", selection: $type) {
                        Text("Debit").tag(TransactionType.debit)
                        Text("Credit").tag(TransactionType.credit)
                    }
                } header: {
                    Text("Expense Details")
                } footer: {
                    if showsAmountHint {
                        Text("Enter an amount above zero, such as \(12.5.formatted(.number.precision(.fractionLength(2)))).")
                            .foregroundStyle(.red)
                    }
                }
                
                Button(action: saveExpense) {
                    Text("Save Expense")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.4))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(parsedAmount == nil)
                .opacity(parsedAmount == nil ? 0.5 : 1)
            }
            .navigationTitle("New Expense?💸")
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
    
    private func saveExpense() {
        guard let amount = parsedAmount else { return }
        
        let newTransaction = Transaction(
            id: transactionListVM.nextTransactionID(),
            date: DateFormatter.allNumericUSA.string(from: date),
            institution: "User",
            account: "User Account",
            merchant: merchant,
            amount: amount,
            type: type.rawValue,
            categoryId: category.id,
            category: category.name,
            isPending: false,
            isTransfer: false,
            isExpense: type == .debit,
            isEdited: false
        )
        
        transactionListVM.addTransaction(newTransaction)
        transactionListVM.saveTransactions() // Save transactions to UserDefaults
        presentationMode.wrappedValue.dismiss()
    }
}

struct AddExpenseView_Previews: PreviewProvider {
    static var previews: some View {
        AddExpenseView()
            .environmentObject(TransactionListViewModel())
            .preferredColorScheme(.dark)
    }
}
