//
//  BillPayPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


import Foundation

final class BillPayPresenter: BillPayPresenterProtocol {
    weak var view: BillPayViewProtocol?
    private let interactor: BillPayInteractorProtocol
    private let bill: BillEntity

    init(view: BillPayViewProtocol, interactor: BillPayInteractorProtocol, bill: BillEntity) {
        self.view = view; self.interactor = interactor; self.bill = bill
    }

    func didTapPay(amountText: String) {
        let sanitized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(sanitized), amount > 0 else {
            view?.showError("Geçerli bir tutar giriniz"); return
        }
        view?.setLoading(true)
        interactor.pay(bill: bill, amount: amount) { [weak self] res in
            DispatchQueue.main.async {
                self?.view?.setLoading(false)
                switch res {
                case .failure(let e): self?.view?.showError(e.localizedDescription)
                case .success: self?.view?.closeWithSuccess()
                }
            }
        }
    }
}
