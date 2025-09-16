//
//  RegisterProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit


protocol RegisterViewProtocol:AnyObject{
    
    func showLoading(_ show: Bool)
    func showError(_ message: String)
}

protocol RegisterPresenterProtocol:AnyObject{
    func viewDidLoad()
    func didTappedRegister(name:String,email:String,password: String,repassword:String)
}

protocol RegisterInteractorProtocol:AnyObject{
    
    func register(name:String,email:String,password: String,completion: @escaping(Result<Void,Error>) -> Void)
}

protocol RegisterRouterProtocol:AnyObject{

    static func createModule(container: AppContainer) -> UIViewController
    func routeToHome(from: UIViewController)
}
