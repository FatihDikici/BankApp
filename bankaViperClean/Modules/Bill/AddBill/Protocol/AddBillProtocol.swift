//
//  AddBillProtocol.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation


protocol AddBillViewProtocol:AnyObject{
    func setLoading(_ loading: Bool)
    func showError(_ message: String)
    func close()
}

protocol AddBillPresenterProtocol:AnyObject{
    func didTapSave(provider: String, subscriberNo: String, nickname: String?)
}


