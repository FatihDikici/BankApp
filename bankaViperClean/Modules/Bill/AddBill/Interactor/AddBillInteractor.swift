//
//  AddBillInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation

class AddBillInteractor{
    
    private let auth: AuthServiceProtocol
    private let firestore: FirestoreServiceProtocol
    
    init(auth: AuthServiceProtocol, firestore: FirestoreServiceProtocol) {
        self.auth = auth
        self.firestore = firestore
    }
    
    func add(provider: String, subscriberNo: String, nickname: String?, completion: @escaping (Error?) -> Void) {
        
        guard let uid = auth.currentUser?.uid else {completion(NSError(domain: "Auth", code: 401));return}
        let entity = BillEntity(id: "will_be_set_by_firestore", provider: provider, subscriberNo: subscriberNo, nickname: nickname, lastAmount: nil, lastPaidAt: nil)
        firestore.addBill(uid: uid, bill: entity, completion: completion)
        
    }
}
