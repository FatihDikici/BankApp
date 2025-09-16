//
//  LoginProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.

import Foundation
import UIKit

protocol LoginViewProtocol:AnyObject{
    
    func showLoading(_ show: Bool)
    func showError(_ message: String)
}
protocol LoginPresenterProtocol:AnyObject{
    
    func viewDidLoad()
    func didTapLogin(email: String,password: String)
    func didTapGoRegister()
}
protocol loginInteractorProtocol:AnyObject{
    
    func login(email: String, password: String, completion: @escaping (Result<Void,Error>) -> Void)
}
protocol LoginRouterProtocol:AnyObject{
    
    static func createModule(container: AppContainer) -> UINavigationController
    func routeToHome(from: UIViewController)
    func routeToRegister(from: UIViewController, container: AppContainer)
}

