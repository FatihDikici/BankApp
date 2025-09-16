//
//  BillPayInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation

class BillPayInteractor:BillPayInteractorProtocol{
    
    private let auth: AuthServiceProtocol
    private let fireftore: FirestoreServiceProtocol
    private let bill : BillEntity
    
    init(auth: AuthServiceProtocol, fireftore: FirestoreServiceProtocol, bill: BillEntity) {
        self.auth = auth
        self.fireftore = fireftore
        self.bill = bill
    }
    
    func pay(bill: BillEntity, amount: Double, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let uid = auth.currentUser?.uid else {
            
            completion(.failure(NSError(domain: "Auth", code: 401))); return
        }
        fireftore.payBill(uid: uid, bill: bill, amount: amount, completion: completion)
    }
}
