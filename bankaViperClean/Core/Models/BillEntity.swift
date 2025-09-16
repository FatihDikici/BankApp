//
//  BillEntity.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


struct BillEntity: Codable {
    let id: String
    let provider: String
    let subscriberNo: String
    let nickname: String?
    let lastAmount: Double?
    let lastPaidAt: Date?
}

struct BillListItemVM {
    let title: String
    let subtitle: String
    let trailing: String?
}
