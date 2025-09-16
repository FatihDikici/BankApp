//
//  AddBillRouter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

class AddBillRouter{
    
    static func createModule(container: AppContainer) -> UIViewController {
        let vc = AddBillViewController()
        let interactor = AddBillInteractor(auth: container.authService, firestore: container.firestoreService)
        let presenter = AddBillPresenter(view: vc, interactor: interactor)
        vc.presenter = presenter
        return vc
    }
}
