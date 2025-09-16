//
//  LoginRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit


class LoginRouter: LoginRouterProtocol{
    
    static func createModule(container: AppContainer) -> UINavigationController {
        let vc = LoginViewController()
        let interactor = LoginInteractor(authService: container.authService, firestore: container.firestoreService)
        let router = LoginRouter()
        let presenter = LoginPresenter(view: vc, interactor: interactor, router: router, fromVC: vc, container: container)
        vc.presenter = presenter
        return UINavigationController(rootViewController: vc)
    }
    func routeToHome(from: UIViewController) {
        let home = HomeRouter.createModule(container: AppContainer.shared)
        from.navigationController?.setViewControllers([home], animated: true)
    }
    
    func routeToRegister(from: UIViewController, container: AppContainer) {
        let register = RegisterRouter.createModule(container: container)
        from.navigationController?.pushViewController(register, animated: true)
    }
}
