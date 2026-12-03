//
//  TransactionList.swift
//  MyExpenses
//
//  Created by Rock on 9/23/2024.
//

import SwiftUI

struct TransactionList: View {
    @EnvironmentObject var transactionListVM: TransactionListViewModel
    var body: some View {
        VStack{
            List{
                //Transaction groups
                ForEach(Array(transactionListVM.groupTransactionsByMonth()),id:\.key){
                    month, transactions in
                    Section{
                        ForEach(transactions){ transaction in
                            TransactionRow(transaction:transaction)
                                // No full swipe: deleting cannot be undone and
                                // there is no backup, so it takes a deliberate tap.
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        transactionListVM.deleteTransaction(id: transaction.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    } header:{
                        //transaction month
                        Text(month)
                    }
                    .listSectionSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .overlay {
                if transactionListVM.transactions.isEmpty {
                    ContentUnavailableView(
                        "No Transactions",
                        systemImage: "list.bullet.rectangle",
                        description: Text("Expenses you add appear here, grouped by month.")
                    )
                }
            }
        }
        .navigationTitle("Transactions")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TransactionList_Previews: PreviewProvider {
    static let transactionListVM: TransactionListViewModel = {
        let transactionListVM = TransactionListViewModel()
        transactionListVM.transactions = transactionListPreviewData
        return transactionListVM
    }()

    static var previews: some View {
        Group {
            NavigationView{
                TransactionList()
            }
            NavigationView {
                TransactionList()
                    .preferredColorScheme(.dark)
            }
        }
        .environmentObject(transactionListVM)
    }
}
