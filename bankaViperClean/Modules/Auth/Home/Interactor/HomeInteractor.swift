//
//  HomeInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation


class HomeInteractor: HomeInteractorProtocol{
    
  
    let authService: AuthServiceProtocol
    let firestore: FirestoreServiceProtocol
    let rates: RatesServiceProtocol
    
    init(authService: AuthServiceProtocol, firestore: FirestoreServiceProtocol,rates: RatesServiceProtocol) {
        self.authService = authService
        self.firestore = firestore
        self.rates = rates
    }
    
    func loadHome(completion: @escaping (Result<(AppUser?, [TransactionEntity]), Error>) -> Void) {
        
        guard let uid = authService.currentUser?.uid else {
            completion(.failure(NSError(
                domain: "Auth", code: 401,
                userInfo: [NSLocalizedDescriptionKey: "Oturum bulunamadı. Lütfen tekrar giriş yapın."]
            )))
            return
        }
        
        firestore.fetchUser(uid: uid) { [weak self] userResult in
            guard let self else {return}
            switch userResult{
            case .failure(let e):
                completion(.failure(e))
            case .success(let user):
                self.firestore.fetchRecentTransaction(uid: uid, limit: 20) { txResult in
                    switch txResult{
                    case .failure(let e): completion(.failure(e))
                    case .success(let txs): completion(.success((user, txs)))
                    }
                }
            }
        }
    }
    
    func loadRates(base: String, symbols: [String], completion: @escaping (Result<[String : Double], Error>) -> Void) {
        rates.fetchLatest(base: base, symbols: symbols, completion: completion)
    }
}
