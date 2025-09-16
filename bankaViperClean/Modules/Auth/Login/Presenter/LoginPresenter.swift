//
//  LoginPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit

class LoginPresenter: LoginPresenterProtocol{
  
    weak var view: LoginViewProtocol?
    let interactor: loginInteractorProtocol
    let router: LoginRouterProtocol
    weak var fromVC: UIViewController?
    let container: AppContainer
    
    init(view: LoginViewProtocol, interactor: loginInteractorProtocol, router: LoginRouterProtocol, fromVC: UIViewController, container: AppContainer) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.fromVC = fromVC
        self.container = container
    }
    
    func viewDidLoad() {}
    
    func didTapLogin(email: String, password: String) {
        view?.showLoading(true)
        interactor.login(email: email, password: password) { [weak self] result in
            
            guard let self else {return}
            self.view?.showLoading(false)
            switch result{
            case .success:
                if let vc = self.fromVC {self.router.routeToHome(from: vc)}
            case .failure(let error):
                self.view?.showError(error.localizedDescription)
            }
        }
    }
    
    func didTapGoRegister() {
        guard let vc = fromVC else {return}
        router.routeToRegister(from: vc, container: container)
    }
    
}
