//
//  RegisterRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//


import UIKit

final class RegisterRouter: RegisterRouterProtocol {
    static func createModule(container: AppContainer) -> UIViewController {
        let vc = RegisterViewController()
        let interactor = RegisterInteractor(authService: container.authService,
                                            firestore: container.firestoreService)
        let router = RegisterRouter()
        let presenter = RegisterPresenter(view: vc, interactor: interactor, router: router, fromVC: vc)
        vc.presenter = presenter
        return vc
    }

    func routeToHome(from: UIViewController) {
        let home = HomeRouter.createModule(container: AppContainer.shared)
            DispatchQueue.main.async {                                   // <- ana thread
                from.navigationController?.setViewControllers([home], animated: true)
            }
    }
}

