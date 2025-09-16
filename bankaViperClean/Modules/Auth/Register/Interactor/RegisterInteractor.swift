//
//  RegisterInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation

class RegisterInteractor: RegisterInteractorProtocol{
    
    let authService: AuthServiceProtocol
    let firestore: FirestoreServiceProtocol
    
    init(authService: AuthServiceProtocol,firestore: FirestoreServiceProtocol){
        self.authService = authService
        self.firestore = firestore
    }
    
    func register(name:String,email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        
        authService.register(email: email, password: password) { [weak self] result in
            guard let self else {return}
            
            switch result{
            case .success(let user):
                let appUser = AppUser(uid: user.uid, email: email,name: name,iban: nil, defaultCurrency: "TRY", balance: 0.0)
                self.firestore.saveUser(appUser) { error in
                        if let error = error { completion(.failure(error)); return }

                        self.firestore.allocateIbanIfNeeded(uid: user.uid) { res in
                            switch res {
                            case .failure(let e):
                                print("IBAN allocate error:", e.localizedDescription)
                                completion(.success(()))
                            case .success(let iban):
                                print("IBAN allocated:", iban)
                                completion(.success(()))
                            }
                        }
                    }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
