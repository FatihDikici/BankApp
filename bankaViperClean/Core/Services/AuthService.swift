//
//  AuthService.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import FirebaseAuth


protocol AuthServiceProtocol{
    
    func login(email:String, password: String, completion: @escaping (Result<User,Error>) -> Void)
    func register(email:String,password:String, completion: @escaping(Result<User,Error>) -> Void)
    func logout() throws
    var currentUser: User? {get}
}


class AuthService: AuthServiceProtocol{
    
    func login(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error)); return
            }
            guard let user = result?.user else {
                
                completion(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey:"User nil"])))
                return
            }
            completion(.success(user))
        }
    }
    
    func register(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let user = result?.user else {
                completion(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedFailureErrorKey: "User nil"])))
                return
            }
            completion(.success(user))
        }
    }
    
    func logout() throws {
        
        try Auth.auth().signOut()
    }
    
    var currentUser: User? {Auth.auth().currentUser}
}
