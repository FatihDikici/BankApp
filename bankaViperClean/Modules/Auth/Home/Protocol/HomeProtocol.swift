//
//  HomeProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit


struct HomeTransactionViewItem{
    let title: String
    let subtitle: String
    let amountText: String
    let isNegative: Bool
}

protocol HomeViewProtocol:AnyObject{
    func updateTotalBalance(text:String)
    func updateTable(items: [HomeTransactionViewItem])
    func setLoading(_ show: Bool)
    func showError(_ error: String)
    
}
protocol HomePresenterProtocol:AnyObject{
    func viewDidLoad()
    func didSelectRow(at index: Int)
    func didPullToRefresh()
    func didTapTransferButton()
    func didTapDepositMoneyButton()
    func didChangeCurrency(to code: String)
}
protocol HomeInteractorProtocol:AnyObject{
    func loadHome(completion: @escaping (Result<(AppUser?, [TransactionEntity]), Error>) -> Void)
    func loadRates(base: String, symbols: [String],completion: @escaping (Result<[String: Double], Error>) -> Void)   
}
protocol HomeRouterProtocol:AnyObject{
    static func createModule(container: AppContainer) -> UIViewController
    func routeToTransactionDetail(from: UIViewController,tx:TransactionEntity)
    func routeToTransfer(from: UIViewController)
    func routeToDepositMoney(from: UIViewController)
}



