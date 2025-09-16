//
//  TransferRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation

import UIKit

final class TransferRouter: TransferRouterProtocol {
    static func createModule(container: AppContainer) -> UIViewController {
        let vc = TransferViewController()
        let interactor = TransferInteractor(authService: container.authService,
                                            firestore: container.firestoreService)
        let router = TransferRouter()
        let presenter = TransferPresenter(view: vc, interactor: interactor, router: router, fromVC: vc)
        vc.presenter = presenter
        return vc
    }

    func close(from: UIViewController) {
        from.navigationController?.popViewController(animated: true)
    }
}
