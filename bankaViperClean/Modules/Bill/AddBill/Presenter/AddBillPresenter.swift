//
//  AddBillPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


class AddBillPresenter: AddBillPresenterProtocol{
    
    weak var view: AddBillViewProtocol?
    private let interactor: AddBillInteractor
    
    init(view: AddBillViewProtocol, interactor: AddBillInteractor) {
        self.view = view
        self.interactor = interactor
    }
    
    func didTapSave(provider: String, subscriberNo: String, nickname: String?) {
        guard !provider.isEmpty else {view?.showError("Sağlayıcı Seçin"); return}
        guard !subscriberNo.trimmingCharacters(in: .whitespaces).isEmpty else {view?.showError("abone numarası zorunlu"); return}
        view?.setLoading(true)
        interactor.add(provider: provider, subscriberNo: subscriberNo, nickname: nickname) { [weak self] err in
            DispatchQueue.main.async {
                self?.view?.setLoading(false)
                if let err = err {self?.view?.showError(err.localizedDescription)}
                else {self?.view?.close()}
            }
        }
    }
}
