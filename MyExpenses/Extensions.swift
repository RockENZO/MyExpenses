//
//  Extensions.swift
//  MyExpenses
//
//  Created by Rock on 9/23/2024.
//

import Foundation
import SwiftUI

extension Color {
    static let appBackground = Color("Background")
    static let appIcon = Color("Icon")
    static let systemBackground = Color(uiColor: .systemBackground)
}

extension String{
    func dateParsed() -> Date{
        guard let parsedDate = TransactionDates.storage.date(from:self) else {return Date()}
        
        return parsedDate
    }
}
extension Date:Strideable{
    func formatted() -> String{
        return self.formatted(.dateTime.year().month().day())
    }
}

extension Double{
    func roundedTo2Digits() -> Double{
        return (self * 100).rounded() / 100
    }
}
