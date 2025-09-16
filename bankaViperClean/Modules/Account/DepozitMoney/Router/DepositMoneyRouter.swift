//
//  DepozitMoneyRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 10.09.2025.
//


import Foundation
import UIKit

class DepositMoneyRouter: DepositMoneyRouterProtocol {
    static func createModule(container: AppContainer) -> UIViewController {
        let view = DepositMoneyViewController()
        let interactor = DepositMoneyInteractor(firestoreService: container.firestoreService, authService: container.authService)
        let router = DepositMoneyRouter()
        let presenter = DepositMoneyPresenter(view: view, interactor: interactor, router: router)

        view.presenter = presenter
        return view
    }

    func navigateBackToHome(from view: DepositMoneyViewProtocol?) {
        guard let viewController = view as? UIViewController else { return }
        viewController.navigationController?.popToRootViewController(animated: true)
    }
}
