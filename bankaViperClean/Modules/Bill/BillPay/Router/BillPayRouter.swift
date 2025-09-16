//
//  BillPayRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

final class BillPayRouter {
    static func createModule(container: AppContainer, bill: BillEntity) -> UIViewController {
        let vc = BillPayViewController(bill: bill)
        let interactor = BillPayInteractor(auth: container.authService, fireftore: container.firestoreService, bill: bill)
        let presenter = BillPayPresenter(view: vc, interactor: interactor, bill: bill)
        vc.presenter = presenter
        return vc
    }
}
