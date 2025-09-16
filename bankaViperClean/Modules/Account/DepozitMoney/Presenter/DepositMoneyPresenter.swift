//
//  DepozitMoneyPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 10.09.2025.
//

import Foundation
import UIKit

class DepositMoneyPresenter: DepositMoneyPresenterProtocol {
    weak var view: DepositMoneyViewProtocol?
    var interactor: DepositMoneyInteractorProtocol?
    var router: DepositMoneyRouterProtocol?

    init(view: DepositMoneyViewProtocol, interactor: DepositMoneyInteractorProtocol, router: DepositMoneyRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.interactor?.presenter = self
    }

    func viewDidLoad() {
      
    }

    func didTapDepositButton(amount: String?) {
        guard let amountText = amount, !amountText.isEmpty else {
            view?.showError(message: "Lütfen yatırılacak miktarı giriniz.")
            return
        }

        guard let depositAmount = Double(amountText.replacingOccurrences(of: ",", with: ".")) else {
            view?.showError(message: "Geçersiz miktar formatı.")
            return
        }

        guard depositAmount > 0 else {
            view?.showError(message: "Yatırılacak miktar sıfırdan büyük olmalı.")
            return
        }
        
        view?.showLoading()
        interactor?.depositMoney(amount: depositAmount, currency: "TRY")
    }
}

extension DepositMoneyPresenter: DepositMoneyInteractorOutputProtocol {
    func depositMoneyDidSucceed() {
        view?.hideLoading()
        view?.showSuccess(message: "Para başarıyla yatırıldı.")
    }

    func depositMoneyDidFail(with error: Error) {
        view?.hideLoading()
        view?.showError(message: "Para yatırma başarısız oldu: \(error.localizedDescription)")
    }
}
