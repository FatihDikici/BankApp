//
//  LoginInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//


import Foundation


class LoginInteractor: loginInteractorProtocol{
    let authService: AuthServiceProtocol
    let firestore: FirestoreServiceProtocol
    
    init(authService: AuthServiceProtocol,firestore: FirestoreServiceProtocol){
        self.authService = authService
        self.firestore = firestore
    }
    
    func login(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        
        authService.login(email: email, password: password) { result in
            
            switch result{
                
            case .success(let user):
                self.firestore.fetchUser(uid: user.uid) { _ in
                    completion(.success(()))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
