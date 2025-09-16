//
//  BillListInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


class BillListInteractor: BillListInteractorProtocol{
    
    let auth: AuthServiceProtocol
    let firestore: FirestoreServiceProtocol
    
    init(auth:AuthServiceProtocol,firestore: FirestoreServiceProtocol) {
        self.auth = auth
        self.firestore = firestore
    }
    
    func fetchBills(completion: @escaping (Result<[BillEntity], Error>) -> Void) {
        guard let uid = auth.currentUser?.uid else {completion(.success([])); return}
        firestore.fetchBills(uid: uid, completion: completion)
    }
    
    func deleteBill(_ bill: BillEntity, completion: @escaping (Error?) -> Void) {
        guard let uid = auth.currentUser?.uid else {completion(NSError(domain: "Auth", code: 401)); return}
        firestore.deleteBill(uid: uid, billId: bill.id, completion: completion)
    }
}
