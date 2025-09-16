//
//  HomePresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import UIKit

class HomePresenter: HomePresenterProtocol{
    
    weak var view: HomeViewProtocol?
    var interactor: HomeInteractorProtocol
    var router: HomeRouterProtocol
    var authService: AuthServiceProtocol
    weak var fromVC: UIViewController?
    
    var transactions: [TransactionEntity] = []
    var user: AppUser?
    
    private var rates: [String: Double] = [:]
    private var displayCurrency: String = "TRY"
    
    
    init(view: HomeViewProtocol, interactor: HomeInteractorProtocol, router: HomeRouterProtocol, authService: AuthServiceProtocol, fromVC: UIViewController ) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.authService = authService
        self.fromVC = fromVC
    }
    
    func viewDidLoad() {
        guard let uid = authService.currentUser?.uid else {
            print("Test transaction creation failed: User not logged in.")
            self.fetch()
            return
        }
        
        self.fetch()
    }
    
    func didSelectRow(at index: Int) {
        guard index < transactions.count, let vc = fromVC else { return }
        router.routeToTransactionDetail(from: vc, tx: transactions[index])
    }
    
    func didPullToRefresh() {
        fetch()
    }
    
    func didTapTransferButton() {
        guard let vc = fromVC else { return }
        router.routeToTransfer(from: vc)
    }
    
    func didTapDepositMoneyButton() {
        guard let vc = fromVC else { return }
        router.routeToDepositMoney(from: vc)
    }

    func fetch() {
        DispatchQueue.main.async { [weak self] in
            self?.view?.setLoading(true)
        }

        interactor.loadHome { [weak self] result in
            guard let self else { return }
            DispatchQueue.main.async {
                self.view?.setLoading(false)

                switch result {
                case .failure(let e):
                    self.view?.showError(e.localizedDescription)

                case .success(let tuple):
                    self.user = tuple.0
                    self.transactions = tuple.1

                    let base = self.user?.defaultCurrency ?? "TRY"
                    self.loadRatesIfNeeded(base: base)
                    self.refreshView()
                }
            }
        }
    }
    private func loadRatesIfNeeded(base: String) {
        interactor.loadRates(base: base, symbols: ["USD","EUR"]) { [weak self] res in
            guard let self else { return }
            DispatchQueue.main.async {
                switch res {
                case .success(let dict):
                    self.rates = dict
                    self.refreshView()
                case .failure:
                    break
                }
            }
        }
    }
    private func refreshView() {
        let base = user?.defaultCurrency ?? "TRY"
        let balance = user?.balance ?? 0.0
        let shownBalance = convert(amount: balance, from: base, to: displayCurrency)
        let balanceText = Self.formatAmount(shownBalance, currency: displayCurrency)
        view?.updateTotalBalance(text: balanceText)

        let items = transactions.map { tx -> HomeTransactionViewItem in
            let dateText = Self.dateFormatter.string(from: tx.date)
            let subtitle = [tx.category, dateText].compactMap { $0 }.joined(separator: " · ")

            let converted = convert(amount: tx.amount, from: tx.currency, to: displayCurrency)
            let amountText = Self.formatAmount(converted, currency: displayCurrency)
            return HomeTransactionViewItem(
                title: tx.title,
                subtitle: subtitle,
                amountText: amountText,
                isNegative: converted < 0
            )
        }
        view?.updateTable(items: items)
    }
    
    private func convert(amount: Double, from: String, to: String) -> Double {
        guard from != to else { return amount }
        if let userBase = user?.defaultCurrency, userBase == from,
           let r = rates[to] { return amount * r }
        if let userBase = user?.defaultCurrency, userBase == to,
           let r = rates[from] { return amount / r }
        if let userBase = user?.defaultCurrency,
           let rFrom = rates[from], let rTo = rates[to] {
            let inBase = amount / rFrom
            return inBase * rTo
        }
        return amount
    }
    
    func didChangeCurrency(to code: String) {
        self.displayCurrency = code
        self.refreshView()
    }

    private static let dateFormatter: DateFormatter = {
           let df = DateFormatter()
           df.dateStyle = .medium
           df.timeStyle = .short
           return df
       }()
    private static func formatAmount(_ value: Double, currency: String) -> String {
           let nf = NumberFormatter()
           nf.numberStyle = .currency
           nf.currencyCode = currency
           nf.maximumFractionDigits = 2
           return nf.string(from: NSNumber(value: value)) ?? "\(value) \(currency)"
       }
}
