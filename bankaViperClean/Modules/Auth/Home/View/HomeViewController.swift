//
//  HomeViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import UIKit

final class HomeViewController: UIViewController, HomeViewProtocol {
    
    var presenter: HomePresenterProtocol!
    
    private var items: [HomeTransactionViewItem] = []
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()
    
    private let contentView = UIView()
    
    private let headerGradientView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 0
        return view
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.text = "Hoş Geldiniz"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.9)
        return label
    }()
    
    private let userNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Sayın Müşterimiz"
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = .white
        return label
    }()
    
    private let balanceCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowRadius = 16
        view.layer.shadowOpacity = 0.15
        return view
    }()
    
    private let balanceIconView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.1)
        view.layer.cornerRadius = 25
        return view
    }()
    
    private let balanceIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "creditcard.fill")
        imageView.tintColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let balanceTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Toplam Bakiye"
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    private let balanceValueLabel: UILabel = {
        let label = UILabel()
        label.text = "₺ —"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .label
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()
    
    private let eyeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "eye"), for: .normal)
        button.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        button.tintColor = .systemGray
        return button
    }()
    
    private let quickActionsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        return stackView
    }()
    
    private let transactionsTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Son İşlemler"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let seeAllButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Tümünü Gör", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0), for: .normal)
        return button
    }()
    
    private let transactionsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let transactionsTableView: UITableView = {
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
        imageView.image = UIImage(systemName: "tray")
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Henüz işlem yok"
        label.textAlignment = .center
        label.textColor = .systemGray
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let emptyStateSubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "İlk işleminizi yapmak için transfer butonunu kullanabilirsiniz"
        label.textAlignment = .center
        label.textColor = .systemGray2
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.numberOfLines = 0
        return label
    }()
    
    private let refresh = UIRefreshControl()
    private let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = .white
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    private var isBalanceHidden = false
    
    private var transactionsContainerViewHeightConstraint: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Faturalar",style: .plain,target: self,action: #selector(openBills))

        transactionsTableView.delegate = self
        transactionsTableView.dataSource = self
        transactionsTableView.register(TableViewCell.self, forCellReuseIdentifier: "TableViewCell")
    }
    @objc private func openBills() {
        let vc = BilllistRouter.createModule(container: AppContainer.shared)
        navigationController?.pushViewController(vc, animated: true)
    }

    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }
    
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        setupScrollView()
        setupHeader()
        setupBalanceCard()
        setupQuickActions()
        setupTransactionsSection()
        setupEmptyState()
        setupRefreshControl()
        setupConstraints()
        setupActions()
        
        // Add gradient to header after view loads
        DispatchQueue.main.async { [weak self] in
            self?.addHeaderGradient()
        }
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = .white
        
        let transferButton = UIBarButtonItem(
            image: UIImage(systemName: "paperplane.fill"),
            style: .plain,
            target: self,
            action: #selector(transferButtonTapped)
        )
        
        let profileButton = UIBarButtonItem(
            image: UIImage(systemName: "person.circle"),
            style: .plain,
            target: self,
            action: #selector(profileButtonTapped)
        )
        
        navigationItem.rightBarButtonItems = [transferButton, profileButton]
        navigationItem.title = ""
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupHeader() {
        contentView.addSubview(headerGradientView)
        headerGradientView.addSubview(welcomeLabel)
        headerGradientView.addSubview(userNameLabel)
        headerGradientView.addSubview(spinner)
        
        headerGradientView.translatesAutoresizingMaskIntoConstraints = false
        welcomeLabel.translatesAutoresizingMaskIntoConstraints = false
        userNameLabel.translatesAutoresizingMaskIntoConstraints = false
        spinner.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupBalanceCard() {
        contentView.addSubview(balanceCardView)
        
        balanceCardView.addSubview(balanceIconView)
        balanceIconView.addSubview(balanceIconImageView)
        balanceCardView.addSubview(balanceTitleLabel)
        balanceCardView.addSubview(balanceValueLabel)
        balanceCardView.addSubview(eyeButton)
        
        [balanceCardView, balanceIconView, balanceIconImageView,
         balanceTitleLabel, balanceValueLabel, eyeButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupQuickActions() {
        contentView.addSubview(quickActionsStackView)
        quickActionsStackView.translatesAutoresizingMaskIntoConstraints = false
        
        let actions = [
            ("Transfer", "paperplane.fill", UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)),
            ("Ödeme", "creditcard.fill", UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0)),
            ("Para Yatır", "arrow.down.left.circle.fill", UIColor(red: 0.4, green: 0.8, blue: 0.6, alpha: 1.0)),
            ("QR", "qrcode", UIColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0)),
            ("Daha Fazla", "ellipsis", UIColor(red: 0.6, green: 0.4, blue: 0.9, alpha: 1.0))
        ]
        
        actions.forEach { title, icon, color in
            let button = createQuickActionButton(title: title, icon: icon, color: color)
            quickActionsStackView.addArrangedSubview(button)
        }
    }
    
    private func createQuickActionButton(title: String, icon: String, color: UIColor) -> UIView {
        let container = UIView()
        
        let button = UIButton(type: .system)
        button.backgroundColor = color.withAlphaComponent(0.1)
        button.layer.cornerRadius = 30
        button.setImage(UIImage(systemName: icon), for: .normal)
        button.tintColor = color
        
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .label
        label.textAlignment = .center
        
        container.addSubview(button)
        container.addSubview(label)
        
        button.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: container.topAnchor),
            button.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            button.widthAnchor.constraint(equalToConstant: 60),
            button.heightAnchor.constraint(equalToConstant: 60),
            
            label.topAnchor.constraint(equalTo: button.bottomAnchor, constant: 8),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        switch title {
        case "Transfer":
            button.addTarget(self, action: #selector(transferButtonTapped), for: .touchUpInside)
        case "Para Yatır":
            button.addTarget(self, action: #selector(depositMoneyButtonTapped), for: .touchUpInside)
        default:
            break
        }
        
        return container
    }
    
    private func setupTransactionsSection() {
        contentView.addSubview(transactionsTitleLabel)
        contentView.addSubview(seeAllButton)
        contentView.addSubview(transactionsContainerView)
        
        transactionsContainerView.addSubview(transactionsTableView)
        
        [transactionsTitleLabel, seeAllButton, transactionsContainerView, transactionsTableView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupEmptyState() {
        transactionsContainerView.addSubview(emptyStateView)
        
        emptyStateView.addSubview(emptyStateImageView)
        emptyStateView.addSubview(emptyStateLabel)
        emptyStateView.addSubview(emptyStateSubtitleLabel)
        
        [emptyStateView, emptyStateImageView, emptyStateLabel, emptyStateSubtitleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupRefreshControl() {
        refresh.addTarget(self, action: #selector(onRefresh), for: .valueChanged)
        scrollView.refreshControl = refresh
    }
    
    private func setupConstraints() {
        transactionsContainerViewHeightConstraint = transactionsContainerView.heightAnchor.constraint(equalToConstant: 200)
        transactionsContainerViewHeightConstraint.isActive = true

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
            headerGradientView.heightAnchor.constraint(equalToConstant: 200),
            
            // Welcome Label
            welcomeLabel.leadingAnchor.constraint(equalTo: headerGradientView.leadingAnchor, constant: 24),
            welcomeLabel.trailingAnchor.constraint(equalTo: headerGradientView.trailingAnchor, constant: -24),
            welcomeLabel.topAnchor.constraint(equalTo: headerGradientView.safeAreaLayoutGuide.topAnchor, constant: 20),
            
            // User Name Label
            userNameLabel.leadingAnchor.constraint(equalTo: welcomeLabel.leadingAnchor),
            userNameLabel.trailingAnchor.constraint(equalTo: welcomeLabel.trailingAnchor),
            userNameLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 10),
            
            // Spinner
            spinner.centerXAnchor.constraint(equalTo: headerGradientView.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 20),
            
            // Balance Card
            balanceCardView.topAnchor.constraint(equalTo: headerGradientView.bottomAnchor, constant: 5),
            balanceCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            balanceCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            balanceCardView.heightAnchor.constraint(equalToConstant: 120),
            
            // Balance Icon View
            balanceIconView.leadingAnchor.constraint(equalTo: balanceCardView.leadingAnchor, constant: 20),
            balanceIconView.topAnchor.constraint(equalTo: balanceCardView.topAnchor, constant: 20),
            balanceIconView.widthAnchor.constraint(equalToConstant: 50),
            balanceIconView.heightAnchor.constraint(equalToConstant: 50),
            
            // Balance Icon Image
            balanceIconImageView.centerXAnchor.constraint(equalTo: balanceIconView.centerXAnchor),
            balanceIconImageView.centerYAnchor.constraint(equalTo: balanceIconView.centerYAnchor),
            balanceIconImageView.widthAnchor.constraint(equalToConstant: 24),
            balanceIconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Balance Title
            balanceTitleLabel.leadingAnchor.constraint(equalTo: balanceIconView.trailingAnchor, constant: 16),
            balanceTitleLabel.topAnchor.constraint(equalTo: balanceIconView.topAnchor),
            
            // Balance Value
            balanceValueLabel.leadingAnchor.constraint(equalTo: balanceTitleLabel.leadingAnchor),
            balanceValueLabel.topAnchor.constraint(equalTo: balanceTitleLabel.bottomAnchor, constant: 4),
            balanceValueLabel.trailingAnchor.constraint(lessThanOrEqualTo: eyeButton.leadingAnchor, constant: -16),
            
            // Eye Button
            eyeButton.trailingAnchor.constraint(equalTo: balanceCardView.trailingAnchor, constant: -20),
            eyeButton.centerYAnchor.constraint(equalTo: balanceCardView.centerYAnchor),
            eyeButton.widthAnchor.constraint(equalToConstant: 30),
            eyeButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Quick Actions
            quickActionsStackView.topAnchor.constraint(equalTo: balanceCardView.bottomAnchor, constant: 32),
            quickActionsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            quickActionsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            quickActionsStackView.heightAnchor.constraint(equalToConstant: 80),
            
            // Transactions Title
            transactionsTitleLabel.topAnchor.constraint(equalTo: quickActionsStackView.bottomAnchor, constant: 32),
            transactionsTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            // See All Button
            seeAllButton.centerYAnchor.constraint(equalTo: transactionsTitleLabel.centerYAnchor),
            seeAllButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Transactions Container
            transactionsContainerView.topAnchor.constraint(equalTo: transactionsTitleLabel.bottomAnchor, constant: 16),
            transactionsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            transactionsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            transactionsContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            // Transactions TableView
            transactionsTableView.topAnchor.constraint(equalTo: transactionsContainerView.topAnchor),
            transactionsTableView.leadingAnchor.constraint(equalTo: transactionsContainerView.leadingAnchor),
            transactionsTableView.trailingAnchor.constraint(equalTo: transactionsContainerView.trailingAnchor),
            transactionsTableView.bottomAnchor.constraint(equalTo: transactionsContainerView.bottomAnchor),
            
            // Empty State View
            emptyStateView.topAnchor.constraint(equalTo: transactionsContainerView.topAnchor, constant: 40),
            emptyStateView.leadingAnchor.constraint(equalTo: transactionsContainerView.leadingAnchor, constant: 20),
            emptyStateView.trailingAnchor.constraint(equalTo: transactionsContainerView.trailingAnchor, constant: -20),
            emptyStateView.bottomAnchor.constraint(equalTo: transactionsContainerView.bottomAnchor, constant: -40),
            
            // Empty State Image
            emptyStateImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 60),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // Empty State Label
            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 16),
            emptyStateLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            // Empty State Subtitle
            emptyStateSubtitleLabel.topAnchor.constraint(equalTo: emptyStateLabel.bottomAnchor, constant: 8),
            emptyStateSubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateSubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptyStateSubtitleLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    private func setupActions() {
        eyeButton.addTarget(self, action: #selector(toggleBalanceVisibility), for: .touchUpInside)
        seeAllButton.addTarget(self, action: #selector(seeAllTransactions), for: .touchUpInside)
    }
    
    private func addHeaderGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.3, green: 0.1, blue: 0.4, alpha: 1.0).cgColor,   // Koyu Menekşe
            UIColor(red: 0.6, green: 0.2, blue: 0.7, alpha: 1.0).cgColor,   // Eflatun
            UIColor(red: 0.9, green: 0.4, blue: 0.8, alpha: 1.0).cgColor    // Fuşya
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = headerGradientView.bounds
        headerGradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
    @objc private func transferButtonTapped() {
        presenter.didTapTransferButton()
    }
    
    @objc private func depositMoneyButtonTapped() {
        presenter.didTapDepositMoneyButton()
    }
    
    @objc private func profileButtonTapped() {}
    
    @objc private func toggleBalanceVisibility() {
        isBalanceHidden.toggle()
        eyeButton.isSelected = isBalanceHidden
        
        UIView.transition(with: balanceValueLabel, duration: 0.3, options: .transitionCrossDissolve) {
            if self.isBalanceHidden {
                self.balanceValueLabel.text = "₺ ••••••"
            } else {
                self.presenter.viewDidLoad()
            }
        }
    }
    
    @objc private func seeAllTransactions() {}
    
    @objc private func onRefresh() {
        presenter.didPullToRefresh()
    }
    
    
    func updateTotalBalance(text: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if !self.isBalanceHidden {
                self.balanceValueLabel.text = text.contains("₺") ? text : "₺ \(text)"
            }
        }
    }
    
    func updateTable(items: [HomeTransactionViewItem]) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.items = items
            self.refresh.endRefreshing()
            
            self.transactionsContainerView.isHidden = false
            
            if items.isEmpty {
                self.emptyStateView.isHidden = false
                self.transactionsContainerViewHeightConstraint.constant = 200
            } else {
                self.emptyStateView.isHidden = true
                let displayItemsCount = min(items.count, 5)
                let height = CGFloat(displayItemsCount * 80)
                self.transactionsContainerViewHeightConstraint.constant = max(height, 80)
            }
            self.transactionsTableView.reloadData()
            self.seeAllButton.isHidden = items.count <= 5
            print("HomeViewController.updateTable -> items.count =", items.count)
        }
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
            
            // Update quick action buttons state
            self.quickActionsStackView.arrangedSubviews.forEach { actionView in
                actionView.alpha = loading ? 0.6 : 1.0
                actionView.isUserInteractionEnabled = !loading
            }
        }
    }
    
    func showError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let alert = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            self.present(alert, animated: true)
            self.refresh.endRefreshing()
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
                size: CGSize(width: size.width, height: 200)
            )
        })
    }
}

extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.prefix(5).count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "TableViewCell", for: indexPath) as? TableViewCell else { return UITableViewCell() }
        let item = items[indexPath.row]
        cell.configure(with: item.title, description: item.subtitle)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didSelectRow(at: indexPath.row)
    }
}
