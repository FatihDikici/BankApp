//
//  HomeRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit

class HomeRouter: HomeRouterProtocol{
    
    static func createModule(container: AppContainer) -> UIViewController {
        let vc = HomeViewController()
        let interactor = HomeInteractor(authService: container.authService, firestore: container.firestoreService, rates: container.ratesService)
        let router = HomeRouter()
        
        let presenter = HomePresenter(view: vc, interactor: interactor, router: router, authService: container.authService, fromVC: vc)
        vc.presenter = presenter
        return vc
    }
    
    func routeToTransactionDetail(from: UIViewController, tx: TransactionEntity) {
        
        let ac = UIAlertController(title: tx.title, message: "Tutar: \(tx.amount) \(tx.currency)\nTip: \(tx.type.rawValue)", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Kapat", style: .cancel))
        from.present(ac, animated: true)
    }
    
    func routeToTransfer(from: UIViewController) {
        let transferVC = TransferRouter.createModule(container: AppContainer.shared)
        from.navigationController?.pushViewController(transferVC, animated: true)
    }
    
    func routeToDepositMoney(from: UIViewController) {
        let depositMoneyVC = DepositMoneyRouter.createModule(container: AppContainer.shared)
        from.navigationController?.pushViewController(depositMoneyVC, animated: true)
    }
}
