//
//  TransferInteractor.swift
//  bankaVIPER
//
//  Created by MB-BTMC001 on 3.09.2025.
//

import Foundation


class TransferInteractor: TransferInteractorProtocol{
    
    let authService: AuthServiceProtocol
    let firestore: FirestoreServiceProtocol
    
    init(authService: AuthServiceProtocol, firestore: FirestoreServiceProtocol) {
        self.authService = authService
        self.firestore = firestore
    }
     
    func performTransfer(toIban: String, amount: Double, note: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        
        guard let uid = authService.currentUser?.uid else {
            completion(.failure(NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Oturum Açılamadı"])))
            return
        }
        firestore.fetchUser(uid: uid) { [weak self] result in
            guard let self else {return}
            switch result{
                
            case .failure(let e): completion(.failure(e))
            case .success(let user):
                let currency = user.defaultCurrency ?? "TRY"
                self.firestore.createTransfer(senderUid: uid, receiverIban: toIban, amount: amount, currency: currency, note: note, completion: completion)
            }
        }
    }
    
    
}

    

