//
//  DepozitMoneyProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 10.09.2025.
//


import Foundation
import UIKit

protocol DepositMoneyViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showSuccess(message: String)
    func showError(message: String)
}

protocol DepositMoneyInteractorProtocol: AnyObject {
    var presenter: DepositMoneyInteractorOutputProtocol? { get set }
    func depositMoney(amount: Double, currency: String)
}


protocol DepositMoneyInteractorOutputProtocol: AnyObject {
    func depositMoneyDidSucceed()
    func depositMoneyDidFail(with error: Error)
}


protocol DepositMoneyPresenterProtocol: AnyObject {
    var view: DepositMoneyViewProtocol? { get set }
    var interactor: DepositMoneyInteractorProtocol? { get set }
    var router: DepositMoneyRouterProtocol? { get set }
    func viewDidLoad()
    func didTapDepositButton(amount: String?)
}

protocol DepositMoneyRouterProtocol: AnyObject {
    static func createModule(container: AppContainer) -> UIViewController
    func navigateBackToHome(from view: DepositMoneyViewProtocol?)
}
