//
//  AppContainer.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation

class AppContainer{
    
    static let shared = AppContainer()
    
    let apiClient: ApiClientProtocol
    let authService: AuthServiceProtocol
    let firestoreService: FirestoreService
    
    let networkClient: NetworkClient
    let ratesService: RatesServiceProtocol
    
    init() {
        let client = ApiClient()
        self.apiClient = client
        self.authService = AuthService()
        self.firestoreService = FirestoreService()
        self.networkClient = AFNetworkClient()
        self.ratesService = RatesService(client: networkClient)
    }
}
