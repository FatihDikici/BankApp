//
//  DepozitMoneyInteractor.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 10.09.2025.
//

import Foundation
import FirebaseAuth

class DepositMoneyInteractor: DepositMoneyInteractorProtocol {
    weak var presenter: DepositMoneyInteractorOutputProtocol?
    private let firestoreService: FirestoreServiceProtocol
    private let authService: AuthServiceProtocol

    init(firestoreService: FirestoreServiceProtocol, authService: AuthServiceProtocol) {
        self.firestoreService = firestoreService
        self.authService = authService
    }

    func depositMoney(amount: Double, currency: String) {
        guard let uid = authService.currentUser?.uid else {
            presenter?.depositMoneyDidFail(with: NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı giriş yapmamış."]))
            return
        }

        firestoreService.depositMoney(uid: uid, amount: amount, currency: currency) { [weak self] result in
            switch result {
            case .success():
                self?.presenter?.depositMoneyDidSucceed()
            case .failure(let error):
                self?.presenter?.depositMoneyDidFail(with: error)
            }
        }
    }
}
