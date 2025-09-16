//
//  BillListPresenter.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

final class BillsListPresenter: BillListPresenterProtocol {
    weak var view: BillListViewProtocol?
    private let interactor: BillListInteractorProtocol
    private let router: BillListRouterProtocol
    private weak var fromVC: UIViewController?

    private var bills: [BillEntity] = []

    init(view: BillListViewProtocol, interactor: BillListInteractorProtocol, router: BillListRouterProtocol, fromVC: UIViewController) {
        self.view = view; self.interactor = interactor; self.router = router; self.fromVC = fromVC
    }

    func viewDidLoad() { fetch() }
    func didPullToRefresh() { fetch() }

    private func fetch() {
        view?.setLoading(true)
        interactor.fetchBills { [weak self] res in
            guard let self else { return }
            DispatchQueue.main.async {
                self.view?.setLoading(false)
                switch res {
                case .failure(let e): self.view?.showError(e.localizedDescription)
                case .success(let arr):
                    self.bills = arr
                    let vms = arr.map { b in
                        BillListItemVM(
                            title: b.nickname?.isEmpty == false ? b.nickname! : b.provider,
                            subtitle: "\(b.provider) · \(b.subscriberNo)",
                            trailing: b.lastAmount.map { Self.formatAmount($0, "TRY") }
                        )
                    }
                    self.view?.showBills(vms)
                }
            }
        }
    }

    func didTapAdd() {
        guard let vc = fromVC else { return }
        router.routeToAdd(from: vc)
    }

    func didSelectRow(at index: Int) {
        guard index < bills.count, let vc = fromVC else { return }
        router.routeToPay(from: vc, bill: bills[index])
    }

    static func formatAmount(_ v: Double, _ currency: String) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencyCode = currency
        nf.maximumFractionDigits = 2
        return nf.string(from: NSNumber(value: v)) ?? "\(v) \(currency)"
    }
}
