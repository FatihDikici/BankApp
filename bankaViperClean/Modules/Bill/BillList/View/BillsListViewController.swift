//
//  BillsListViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

final class BillsListViewController: UIViewController, BillListViewProtocol {
    var presenter: BillListPresenterProtocol!
    
    private var items: [BillListItemVM] = []
    
    private var billsContainerViewHeightConstraint: NSLayoutConstraint!
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()
    
    private let contentView = UIView()
    
    private let headerGradientView: UIView = {
        let view = UIView()
        return view
    }()
    
    private let headerContentView = UIView()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Faturalarım"
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = .white
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Kayıtlı faturalarınızı görüntüleyin ve yönetin"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.9)
        return label
    }()

    private let statsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    private let totalBillsCard = StatsCardView(
        title: "Toplam Fatura",
        value: "0",
        icon: "doc.text.fill",
        color: UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
    )
    
    private let activeBillsCard = StatsCardView(
        title: "Aktif Fatura",
        value: "0",
        icon: "checkmark.circle.fill",
        color: UIColor.systemGreen
    )
    
    private let billsSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Fatura Listesi"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let billsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let billsTableView: UITableView = {
        let tableView = UITableView()
        tableView.showsVerticalScrollIndicator = false
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.isHidden = true
        return view
    }()
    
    private let emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "doc.text.magnifyingglass")
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let emptyStateTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Henüz Fatura Yok"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let emptyStateSubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "İlk faturanızı eklemek için + butonunu kullanabilirsiniz"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let addFirstBillButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("İlk Faturamı Ekle", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    private let refresh = UIRefreshControl()
    private let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = .white
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    private let floatingAddButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .white
        button.layer.cornerRadius = 28
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 12
        button.layer.shadowOpacity = 0.3
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
        
        billsTableView.delegate = self
        billsTableView.dataSource = self
        billsTableView.register(TableViewCell.self, forCellReuseIdentifier: "TableViewCell")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
        presenter.viewDidLoad()
    }
    
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        setupScrollView()
        setupHeader()
        setupStatsCards()
        setupBillsSection()
        setupEmptyState()
        setupFloatingButton()
        setupRefreshControl()
        setupConstraints()
        setupActions()
        
        // Add gradient after view loads
        DispatchQueue.main.async { [weak self] in
            self?.addHeaderGradient()
        }
    }
    
    private func setupNavigationBar() {
        title = ""
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = .white
        
        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addBill)
        )
        navigationItem.rightBarButtonItem = addButton
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupHeader() {
        contentView.addSubview(headerGradientView)
        headerGradientView.addSubview(headerContentView)
        headerContentView.addSubview(titleLabel)
        headerContentView.addSubview(subtitleLabel)
        headerContentView.addSubview(spinner)
        
        [headerGradientView, headerContentView, titleLabel, subtitleLabel, spinner].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupStatsCards() {
        contentView.addSubview(statsContainerView)
        
        let stackView = UIStackView(arrangedSubviews: [totalBillsCard, activeBillsCard])
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        
        statsContainerView.addSubview(stackView)
        
        stackView.translatesAutoresizingMaskIntoConstraints = false
        statsContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: statsContainerView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: statsContainerView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: statsContainerView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor,constant: 5)
        ])
    }
    
    private func setupBillsSection() {
        contentView.addSubview(billsSectionTitleLabel)
        contentView.addSubview(billsContainerView)
        billsContainerView.addSubview(billsTableView)
        
        [billsSectionTitleLabel, billsContainerView, billsTableView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupEmptyState() {
        billsContainerView.addSubview(emptyStateView)
        
        emptyStateView.addSubview(emptyStateImageView)
        emptyStateView.addSubview(emptyStateTitleLabel)
        emptyStateView.addSubview(emptyStateSubtitleLabel)
        emptyStateView.addSubview(addFirstBillButton)
        
        [emptyStateView, emptyStateImageView, emptyStateTitleLabel,
         emptyStateSubtitleLabel, addFirstBillButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupFloatingButton() {
        view.addSubview(floatingAddButton)
        floatingAddButton.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupRefreshControl() {
        refresh.addTarget(self, action: #selector(onRefresh), for: .valueChanged)
        scrollView.refreshControl = refresh
        refresh.tintColor = .white
    }
    
    private func setupConstraints() {
        billsContainerViewHeightConstraint = billsContainerView.heightAnchor.constraint(equalToConstant: 300) // Initial height for empty state
        billsContainerViewHeightConstraint.isActive = true
        
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header Gradient View
            headerGradientView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerGradientView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerGradientView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerGradientView.heightAnchor.constraint(equalToConstant: 180),
            
            // Header Content View
            headerContentView.leadingAnchor.constraint(equalTo: headerGradientView.leadingAnchor, constant: 24),
            headerContentView.trailingAnchor.constraint(equalTo: headerGradientView.trailingAnchor, constant: -24),
            headerContentView.topAnchor.constraint(equalTo: headerGradientView.safeAreaLayoutGuide.topAnchor, constant: 20),
            headerContentView.bottomAnchor.constraint(equalTo: headerGradientView.bottomAnchor, constant: -20),
            
            // Title Label
            titleLabel.topAnchor.constraint(equalTo: headerContentView.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: headerContentView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: headerContentView.trailingAnchor),
            
            // Subtitle Label
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: headerContentView.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: headerContentView.trailingAnchor),
            
            // Spinner
            spinner.centerXAnchor.constraint(equalTo: headerContentView.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 20),
            
            // Stats Container
            statsContainerView.topAnchor.constraint(equalTo: headerGradientView.bottomAnchor, constant: 5),
            statsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            statsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            statsContainerView.heightAnchor.constraint(equalToConstant: 80),
            
            // Bills Section Title
            billsSectionTitleLabel.topAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: 32),
            billsSectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            billsSectionTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Bills Container
            billsContainerView.topAnchor.constraint(equalTo: billsSectionTitleLabel.bottomAnchor, constant: 16),
            billsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            billsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            billsContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -100),
            
            // Bills TableView
            billsTableView.topAnchor.constraint(equalTo: billsContainerView.topAnchor),
            billsTableView.leadingAnchor.constraint(equalTo: billsContainerView.leadingAnchor),
            billsTableView.trailingAnchor.constraint(equalTo: billsContainerView.trailingAnchor),
            billsTableView.bottomAnchor.constraint(equalTo: billsContainerView.bottomAnchor),
            
            // Empty State View
            emptyStateView.topAnchor.constraint(equalTo: billsContainerView.topAnchor, constant: 40),
            emptyStateView.leadingAnchor.constraint(equalTo: billsContainerView.leadingAnchor, constant: 20),
            emptyStateView.trailingAnchor.constraint(equalTo: billsContainerView.trailingAnchor, constant: -20),
            emptyStateView.bottomAnchor.constraint(equalTo: billsContainerView.bottomAnchor, constant: -40),
            
            // Empty State Image
            emptyStateImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 80),
            
            // Empty State Title
            emptyStateTitleLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 20),
            emptyStateTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            // Empty State Subtitle
            emptyStateSubtitleLabel.topAnchor.constraint(equalTo: emptyStateTitleLabel.bottomAnchor, constant: 8),
            emptyStateSubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateSubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            // Add First Bill Button
            addFirstBillButton.topAnchor.constraint(equalTo: emptyStateSubtitleLabel.bottomAnchor, constant: 24),
            addFirstBillButton.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            addFirstBillButton.widthAnchor.constraint(equalToConstant: 200),
            addFirstBillButton.heightAnchor.constraint(equalToConstant: 44),
            addFirstBillButton.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            
            // Floating Add Button
            floatingAddButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            floatingAddButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            floatingAddButton.widthAnchor.constraint(equalToConstant: 56),
            floatingAddButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func setupActions() {
        addFirstBillButton.addTarget(self, action: #selector(addBill), for: .touchUpInside)
        floatingAddButton.addTarget(self, action: #selector(addBill), for: .touchUpInside)
    }
    
    private func addHeaderGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.4, green: 0.6, blue: 1.0, alpha: 1.0).cgColor,
            UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0).cgColor,
            UIColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = headerGradientView.bounds
        headerGradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "TableViewCell", for: indexPath) as? TableViewCell else { return UITableViewCell() }
        let item = items[indexPath.row]
        cell.configure(with: item.title, description: item.subtitle)
        return cell
    }
    
    // MARK: - UITableViewDelegate
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didSelectRow(at: indexPath.row)
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            showDeleteConfirmation(for: indexPath.row)
        }
    }
    
    private func getProviderInfo(for title: String) -> (String, UIColor, UIColor) {
        let lowercaseTitle = title.lowercased()
        
        if lowercaseTitle.contains("elektrik") {
            return ("bolt.fill", UIColor.systemYellow, UIColor.systemYellow.withAlphaComponent(0.1))
        } else if lowercaseTitle.contains("su") {
            return ("drop.fill", UIColor.systemBlue, UIColor.systemBlue.withAlphaComponent(0.1))
        } else if lowercaseTitle.contains("doğalgaz") || lowercaseTitle.contains("gaz") {
            return ("flame.fill", UIColor.systemOrange, UIColor.systemOrange.withAlphaComponent(0.1))
        } else if lowercaseTitle.contains("internet") {
            return ("wifi", UIColor.systemPurple, UIColor.systemPurple.withAlphaComponent(0.1))
        } else if lowercaseTitle.contains("telefon") {
            return ("phone.fill", UIColor.systemGreen, UIColor.systemGreen.withAlphaComponent(0.1))
        } else {
            return ("doc.text.fill", UIColor.systemGray, UIColor.systemGray.withAlphaComponent(0.1))
        }
    }
    
    @objc private func onRefresh() {
        presenter.didPullToRefresh()
    }
    
    @objc private func addBill() {
        UIView.animate(withDuration: 0.1, animations: {
            self.floatingAddButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.floatingAddButton.transform = .identity
            }
        }
        
        presenter.didTapAdd()
    }
    private func showDeleteConfirmation(for index: Int) {
        let item = items[index]
        
        let alert = UIAlertController(
            title: "Fatura Sil",
            message: "\(item.title) faturasını silmek istediğinizden emin misiniz?",
            preferredStyle: .alert
        )
        
        let deleteAction = UIAlertAction(title: "Sil", style: .destructive) { [weak self] _ in
            self?.deleteBill(at: index)
        }
        
        let cancelAction = UIAlertAction(title: "İptal", style: .cancel)
        
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    private func deleteBill(at index: Int) {
        self.items.remove(at: index)
        self.billsTableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .fade)
        self.updateBillsList()
        
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    func setLoading(_ loading: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if loading {
                self.spinner.startAnimating()
            } else {
                self.spinner.stopAnimating()
            }
            
            self.view.isUserInteractionEnabled = !loading
            
            self.floatingAddButton.alpha = loading ? 0.6 : 1.0
            self.floatingAddButton.isEnabled = !loading
        }
    }
    
    func showError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let alert = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            self.present(alert, animated: true)
            self.refresh.endRefreshing()
            
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func showBills(_ items: [BillListItemVM]) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.items = items
            self.refresh.endRefreshing()
            self.updateBillsList()
            self.updateStatsCards()
        }
    }
    
    private func updateBillsList() {
        billsContainerView.isHidden = false
        
        if items.isEmpty {
            emptyStateView.isHidden = false
            floatingAddButton.isHidden = true
            billsContainerViewHeightConstraint.constant = 300
        } else {
            emptyStateView.isHidden = true
            floatingAddButton.isHidden = false
            billsContainerViewHeightConstraint.constant = CGFloat(items.count * 80)
        }
        billsTableView.reloadData()
    }
    
    private func updateStatsCards() {
        let totalCount = items.count
        let activeCount = items.filter { !($0.trailing?.contains("Pasif") ?? false) }.count
        
        // Update stats with animation
        UIView.animate(withDuration: 0.5, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.totalBillsCard.updateValue("\(totalCount)")
            self.activeBillsCard.updateValue("\(activeCount)")
        }
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerGradientView.layer.sublayers?.first?.frame = headerGradientView.bounds
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        
        coordinator.animate(alongsideTransition: { _ in
            // Update gradient frame on rotation
            self.headerGradientView.layer.sublayers?.first?.frame = CGRect(
                origin: .zero,
                size: CGSize(width: size.width, height: 180)
            )
        })
    }
}

extension BillsListViewController: UITableViewDataSource, UITableViewDelegate {}

class StatsCardView: UIView {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let iconContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        return view
    }()
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    init(title: String, value: String, icon: String, color: UIColor) {
        super.init(frame: .zero)
        
        titleLabel.text = title
        valueLabel.text = value
        iconImageView.image = UIImage(systemName: icon)
        iconImageView.tintColor = color
        iconContainerView.backgroundColor = color.withAlphaComponent(0.1)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 16
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.1
        
        addSubview(iconContainerView)
        iconContainerView.addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(valueLabel)
        
        [iconContainerView, iconImageView, titleLabel, valueLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            iconContainerView.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            iconContainerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            iconContainerView.widthAnchor.constraint(equalToConstant: 32),
            iconContainerView.heightAnchor.constraint(equalToConstant: 32),
            
            iconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 16),
            iconImageView.heightAnchor.constraint(equalToConstant: 16),
            
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: iconContainerView.leadingAnchor, constant: -8),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            valueLabel.trailingAnchor.constraint(lessThanOrEqualTo: iconContainerView.leadingAnchor, constant: -8),
            valueLabel.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -16)
        ])
    }
    
    func updateValue(_ newValue: String) {
        valueLabel.text = newValue
        
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.3
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.1
        pulseAnimation.autoreverses = true
        valueLabel.layer.add(pulseAnimation, forKey: "pulse")
    }
}
