//
//  BillListProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

protocol BillListViewProtocol:AnyObject{
    func setLoading(_ loading:Bool)
    func showError(_ message: String)
    func showBills(_ items: [BillListItemVM])
}
protocol BillListPresenterProtocol:AnyObject{
    func viewDidLoad()
    func didPullToRefresh()
    func didTapAdd()
    func didSelectRow(at index: Int)
}
protocol BillListInteractorProtocol:AnyObject{
    
    func fetchBills(completion: @escaping (Result<[BillEntity], Error>) -> Void)
    func deleteBill(_ bill: BillEntity, completion: @escaping (Error?) -> Void)
    
}
protocol BillListRouterProtocol:AnyObject{
      static func createModule(container: AppContainer) -> UIViewController
      func routeToAdd(from: UIViewController)
      func routeToPay(from: UIViewController, bill: BillEntity)
}

