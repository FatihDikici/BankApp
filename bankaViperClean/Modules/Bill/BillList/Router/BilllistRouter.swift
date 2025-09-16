//
//  BilllistRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

class BilllistRouter: BillListRouterProtocol{
    
    
    static func createModule(container: AppContainer) -> UIViewController {
         let vc = BillsListViewController()
        let interactor = BillListInteractor(auth: container.authService, firestore: container.firestoreService)
         let router = BilllistRouter()
         let presenter = BillsListPresenter(view: vc, interactor: interactor, router: router, fromVC: vc)
         vc.presenter = presenter
         return vc
     }

     func routeToAdd(from: UIViewController) {
         let vc = AddBillRouter.createModule(container: AppContainer.shared)
         from.navigationController?.pushViewController(vc, animated: true)
     }

     func routeToPay(from: UIViewController, bill: BillEntity) {
         let vc = BillPayRouter.createModule(container: AppContainer.shared, bill: bill)
         from.navigationController?.pushViewController(vc, animated: true)
     }
}
