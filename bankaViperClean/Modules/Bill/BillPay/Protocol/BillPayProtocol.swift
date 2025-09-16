//
//  BillPayProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


protocol BillPayViewProtocol:AnyObject{
    
    func setLoading(_ loading: Bool)
    func showError(_ message: String)
    func closeWithSuccess()
}

protocol BillPayPresenterProtocol:AnyObject{
    func didTapPay(amountText: String)
}

protocol BillPayInteractorProtocol:AnyObject{
    func pay(bill: BillEntity, amount: Double, completion: @escaping (Result<Void, Error>) -> Void)
}
