//
//  RegisterPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit

class RegisterPresenter: RegisterPresenterProtocol{
    
    weak var view: RegisterViewProtocol?
    var interactor: RegisterInteractorProtocol
    var router: RegisterRouterProtocol
    weak var fromVC: UIViewController?
    
    init(view: RegisterViewProtocol, interactor: RegisterInteractorProtocol, router: RegisterRouterProtocol, fromVC: UIViewController) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.fromVC = fromVC
    }
    
    func viewDidLoad() {}
    
    func didTappedRegister(name: String, email: String, password: String, repassword: String) {
        
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            view?.showError("Lütfen ad-soyad giriniz."); return
        }
        guard email.contains("@"), email.contains(".") else {
            view?.showError("Geçerli bir e-posta giriniz."); return
        }
        guard password.count >= 6 else {
            view?.showError("Şifre en az 6 karakter olmalı."); return
        }
        guard password == repassword else {
            view?.showError("Şifreler eşleşmiyor."); return
        }
        
        view?.showLoading(true)
        interactor.register(name: name, email: email, password: password) { [weak self] result in
            guard let self else {return}
            
            DispatchQueue.main.async {
                self.view?.showLoading(false)
                switch result {
                case .success:
                    if let vc = self.fromVC {
                        self.router.routeToHome(from: vc) 
                    }
                case .failure(let e):
                    self.view?.showError(e.localizedDescription)
                }
            }
        }
    }
}
