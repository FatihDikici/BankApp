//
//  TransferPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//


import Foundation
import UIKit

class TransferPresenter: TransferPresenterProtocol{
    
    weak var view: TransferViewProtocol?
    var interactor: TransferInteractorProtocol
    var router: TransferRouterProtocol
    
    weak var fromVC: UIViewController?
    
    init(view: TransferViewProtocol, interactor: TransferInteractorProtocol, router: TransferRouterProtocol, fromVC: UIViewController) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.fromVC = fromVC
    }
    
    
    func viewDidLoad() {}
    
    func didTapSubmit(iban: String, amountText: String, note: String) {
        
        let trimmedIban = iban.replacingOccurrences(of: " ", with:"").uppercased()
        guard Self.validateTRIban(trimmedIban) else {
            view?.showError("Lütfen Geçerli bir iban giriniz.")
            return
        }
        
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")), amount > 0 else {
            view?.showError("Tutar 0 dan büyük olmalıdır.")
            return
        }
        
        view?.setLoading(true)
        interactor.performTransfer(toIban: trimmedIban, amount: amount, note: note) { [weak self] result in
            guard let self else {return}
            view?.setLoading(false)
            
            switch result{
            case .success:
                self.view?.showSuccessAndClose()
                if let vc = self.fromVC {self.router.close(from: vc)}
            case .failure(let e as NSError):
                if e.code == 402 {
                    view?.showError("Yetersiz bakiye")
                    
                }else{
                    
                    self.view?.showError(e.localizedDescription)
                }
            }
        }
    }
    static func validateTRIban(_ iban: String) -> Bool {
            guard iban.hasPrefix("TR"), iban.count == 26 else { return false }
            // IBAN mod-97 kontrolü:
            // 1) İlk 4 karakteri sona at, harfleri 10..35'e çevir, dev sayıyı 97'ye modla.
            let rotated = iban.dropFirst(4) + iban.prefix(4)
            let expanded = rotated.map { ch -> String in
                if let ascii = ch.asciiValue, ch.isLetter {
                    return String(Int(ascii) - 55) // A=10
                } else {
                    return String(ch)
                }
            }.joined()

            var remainder = 0
            for c in expanded {
                if let d = c.wholeNumberValue {
                    remainder = (remainder * 10 + d) % 97
                }
            }
            return remainder == 1
        }
    }

