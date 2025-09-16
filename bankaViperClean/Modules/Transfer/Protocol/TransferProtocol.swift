//
//  TransferProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//


import Foundation
import UIKit

protocol TransferViewProtocol:AnyObject{
    func setLoading(_ loading: Bool)
    func showError(_ message: String)
    func showSuccessAndClose()
}

protocol TransferPresenterProtocol:AnyObject{
    
    func viewDidLoad()
    func didTapSubmit(iban:String,amountText:String,note:String)
}
protocol TransferInteractorProtocol:AnyObject{
    
    func performTransfer(toIban:String,amount:Double,note:String?,completion: @escaping (Result<Void,Error>) -> Void)
}
protocol TransferRouterProtocol:AnyObject{
    static func createModule(container: AppContainer) -> UIViewController
    func close(from: UIViewController)
}
