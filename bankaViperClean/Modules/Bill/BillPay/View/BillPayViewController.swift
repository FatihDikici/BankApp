//
//  BillPayViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

final class BillPayViewController: UIViewController, BillPayViewProtocol {
    var presenter: BillPayPresenterProtocol!
    
    private let bill: BillEntity
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .onDrag
        return scrollView
    }()
    
    private let contentView = UIView()
    
    // Header Section
    private let headerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    private let billIconContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 35
        return view
    }()
    
    private let billIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let billTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let billSubtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()
    
    // Bill Info Card
    private let billInfoCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let providerLabel: UILabel = {
        let label = UILabel()
        label.text = "Fatura Sağlayıcısı"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let providerValueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let subscriberLabel: UILabel = {
        let label = UILabel()
        label.text = "Abone Numarası"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let subscriberValueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        return view
    }()
    
    // Payment Section
    private let paymentSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Ödeme Tutarı"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let amountContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let currencyLabel: UILabel = {
        let label = UILabel()
        label.text = "₺"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        return label
    }()
    
    private let amountField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "0,00"
        textField.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        textField.keyboardType = .decimalPad
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        textField.textAlignment = .center
        textField.textColor = .label
        return textField
    }()
    
    // Quick Amount Buttons
    private let quickAmountStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 12
        return stackView
    }()
    
    // Payment Summary
    private let summaryContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.1)
        view.layer.cornerRadius = 12
        view.isHidden = true
        return view
    }()
    
    private let summaryTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Ödeme Özeti"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        return label
    }()
    
    private let summaryAmountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .label
        return label
    }()
    
    private let summaryProviderLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    // Pay Button
    private let payButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Fatura Öde", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 14
        button.layer.shadowColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        button.isEnabled = false
        button.alpha = 0.6
        return button
    }()
    
    private let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    // Security Info
    private let securityInfoView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
        view.layer.cornerRadius = 12
        return view
    }()
    
    private let securityIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "shield.fill")
        imageView.tintColor = UIColor.systemGreen
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let securityLabel: UILabel = {
        let label = UILabel()
        label.text = "Ödemeniz 256-bit SSL şifreleme ile güvence altındadır"
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.systemGreen
        label.numberOfLines = 0
        return label
    }()
    
    private let quickAmounts = [50, 100, 200, 500]
    
    // MARK: - Initialization
    
    init(bill: BillEntity) {
        self.bill = bill
        super.init(nibName: nil, bundle: nil)
        title = ""
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBillInfo()
        setupActions()
        setupTextFieldDelegates()
        setupKeyboardObservers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        setupScrollView()
        setupHeader()
        setupBillInfoCard()
        setupPaymentSection()
        setupQuickAmountButtons()
        setupPaymentSummary()
        setupSecurityInfo()
        setupConstraints()
        
        // Setup bill-specific styling
        DispatchQueue.main.async { [weak self] in
            self?.setupBillStyling()
        }
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        
        let cancelButton = UIBarButtonItem(
            title: "İptal",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        navigationItem.leftBarButtonItem = cancelButton
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupHeader() {
        contentView.addSubview(headerContainerView)
        headerContainerView.addSubview(billIconContainerView)
        billIconContainerView.addSubview(billIconImageView)
        headerContainerView.addSubview(billTitleLabel)
        headerContainerView.addSubview(billSubtitleLabel)
        
        [headerContainerView, billIconContainerView, billIconImageView,
         billTitleLabel, billSubtitleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupBillInfoCard() {
        contentView.addSubview(billInfoCardView)
        
        billInfoCardView.addSubview(providerLabel)
        billInfoCardView.addSubview(providerValueLabel)
        billInfoCardView.addSubview(separatorView)
        billInfoCardView.addSubview(subscriberLabel)
        billInfoCardView.addSubview(subscriberValueLabel)
        
        [billInfoCardView, providerLabel, providerValueLabel,
         separatorView, subscriberLabel, subscriberValueLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupPaymentSection() {
        contentView.addSubview(paymentSectionTitleLabel)
        contentView.addSubview(amountContainerView)
        
        amountContainerView.addSubview(currencyLabel)
        amountContainerView.addSubview(amountField)
        
        contentView.addSubview(payButton)
        contentView.addSubview(spinner)
        
        [paymentSectionTitleLabel, amountContainerView, currencyLabel,
         amountField, payButton, spinner].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupQuickAmountButtons() {
        contentView.addSubview(quickAmountStackView)
        quickAmountStackView.translatesAutoresizingMaskIntoConstraints = false
        
        quickAmounts.forEach { amount in
            let button = createQuickAmountButton(amount: amount)
            quickAmountStackView.addArrangedSubview(button)
        }
    }
    
    private func createQuickAmountButton(amount: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("₺\(amount)", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.backgroundColor = .systemBackground
        button.setTitleColor(UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0), for: .normal)
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        
        button.addTarget(self, action: #selector(quickAmountTapped(_:)), for: .touchUpInside)
        button.tag = amount
        
        return button
    }
    
    private func setupPaymentSummary() {
        contentView.addSubview(summaryContainerView)
        summaryContainerView.addSubview(summaryTitleLabel)
        summaryContainerView.addSubview(summaryAmountLabel)
        summaryContainerView.addSubview(summaryProviderLabel)
        
        [summaryContainerView, summaryTitleLabel, summaryAmountLabel, summaryProviderLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupSecurityInfo() {
        contentView.addSubview(securityInfoView)
        securityInfoView.addSubview(securityIconImageView)
        securityInfoView.addSubview(securityLabel)
        
        [securityInfoView, securityIconImageView, securityLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupBillInfo() {
        billTitleLabel.text = bill.nickname ?? bill.provider
        billSubtitleLabel.text = "Fatura Ödeme"
        providerValueLabel.text = bill.provider
        subscriberValueLabel.text = bill.subscriberNo
    }
    
    private func setupBillStyling() {
        let (iconName, iconColor, bgColor) = getBillProviderInfo(for: bill.provider)
        
        billIconImageView.image = UIImage(systemName: iconName)
        billIconImageView.tintColor = .white
        
        // Add gradient to icon container
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            iconColor.cgColor,
            iconColor.withAlphaComponent(0.8).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = billIconContainerView.bounds
        gradientLayer.cornerRadius = 35
        
        billIconContainerView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func getBillProviderInfo(for provider: String) -> (String, UIColor, UIColor) {
        let lowercaseProvider = provider.lowercased()
        
        if lowercaseProvider.contains("elektrik") {
            return ("bolt.fill", UIColor.systemYellow, UIColor.systemYellow.withAlphaComponent(0.1))
        } else if lowercaseProvider.contains("su") {
            return ("drop.fill", UIColor.systemBlue, UIColor.systemBlue.withAlphaComponent(0.1))
        } else if lowercaseProvider.contains("doğalgaz") || lowercaseProvider.contains("gaz") {
            return ("flame.fill", UIColor.systemOrange, UIColor.systemOrange.withAlphaComponent(0.1))
        } else if lowercaseProvider.contains("internet") {
            return ("wifi", UIColor.systemPurple, UIColor.systemPurple.withAlphaComponent(0.1))
        } else if lowercaseProvider.contains("telefon") {
            return ("phone.fill", UIColor.systemGreen, UIColor.systemGreen.withAlphaComponent(0.1))
        } else {
            return ("doc.text.fill", UIColor.systemGray, UIColor.systemGray.withAlphaComponent(0.1))
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header Container
            headerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            headerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Bill Icon Container
            billIconContainerView.topAnchor.constraint(equalTo: headerContainerView.topAnchor),
            billIconContainerView.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            billIconContainerView.widthAnchor.constraint(equalToConstant: 70),
            billIconContainerView.heightAnchor.constraint(equalToConstant: 70),
            
            // Bill Icon Image
            billIconImageView.centerXAnchor.constraint(equalTo: billIconContainerView.centerXAnchor),
            billIconImageView.centerYAnchor.constraint(equalTo: billIconContainerView.centerYAnchor),
            billIconImageView.widthAnchor.constraint(equalToConstant: 32),
            billIconImageView.heightAnchor.constraint(equalToConstant: 32),
            
            // Bill Title Label
            billTitleLabel.topAnchor.constraint(equalTo: billIconContainerView.bottomAnchor, constant: 16),
            billTitleLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor),
            billTitleLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor),
            
            // Bill Subtitle Label
            billSubtitleLabel.topAnchor.constraint(equalTo: billTitleLabel.bottomAnchor, constant: 4),
            billSubtitleLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor),
            billSubtitleLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor),
            billSubtitleLabel.bottomAnchor.constraint(equalTo: headerContainerView.bottomAnchor),
            
            // Bill Info Card
            billInfoCardView.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 24),
            billInfoCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            billInfoCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Provider Label
            providerLabel.topAnchor.constraint(equalTo: billInfoCardView.topAnchor, constant: 20),
            providerLabel.leadingAnchor.constraint(equalTo: billInfoCardView.leadingAnchor, constant: 20),
            providerLabel.trailingAnchor.constraint(equalTo: billInfoCardView.trailingAnchor, constant: -20),
            
            // Provider Value Label
            providerValueLabel.topAnchor.constraint(equalTo: providerLabel.bottomAnchor, constant: 4),
            providerValueLabel.leadingAnchor.constraint(equalTo: billInfoCardView.leadingAnchor, constant: 20),
            providerValueLabel.trailingAnchor.constraint(equalTo: billInfoCardView.trailingAnchor, constant: -20),
            
            // Separator View
            separatorView.topAnchor.constraint(equalTo: providerValueLabel.bottomAnchor, constant: 16),
            separatorView.leadingAnchor.constraint(equalTo: billInfoCardView.leadingAnchor, constant: 20),
            separatorView.trailingAnchor.constraint(equalTo: billInfoCardView.trailingAnchor, constant: -20),
            separatorView.heightAnchor.constraint(equalToConstant: 1),
            
            // Subscriber Label
            subscriberLabel.topAnchor.constraint(equalTo: separatorView.bottomAnchor, constant: 16),
            subscriberLabel.leadingAnchor.constraint(equalTo: billInfoCardView.leadingAnchor, constant: 20),
            subscriberLabel.trailingAnchor.constraint(equalTo: billInfoCardView.trailingAnchor, constant: -20),
            
            // Subscriber Value Label
            subscriberValueLabel.topAnchor.constraint(equalTo: subscriberLabel.bottomAnchor, constant: 4),
            subscriberValueLabel.leadingAnchor.constraint(equalTo: billInfoCardView.leadingAnchor, constant: 20),
            subscriberValueLabel.trailingAnchor.constraint(equalTo: billInfoCardView.trailingAnchor, constant: -20),
            subscriberValueLabel.bottomAnchor.constraint(equalTo: billInfoCardView.bottomAnchor, constant: -20),
            
            // Payment Section Title
            paymentSectionTitleLabel.topAnchor.constraint(equalTo: billInfoCardView.bottomAnchor, constant: 32),
            paymentSectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            paymentSectionTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Amount Container
            amountContainerView.topAnchor.constraint(equalTo: paymentSectionTitleLabel.bottomAnchor, constant: 16),
            amountContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            amountContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            amountContainerView.heightAnchor.constraint(equalToConstant: 80),
            
            // Currency Label
            currencyLabel.leadingAnchor.constraint(equalTo: amountContainerView.leadingAnchor, constant: 20),
            currencyLabel.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            
            // Amount Field
            amountField.leadingAnchor.constraint(equalTo: currencyLabel.trailingAnchor, constant: 8),
            amountField.trailingAnchor.constraint(equalTo: amountContainerView.trailingAnchor, constant: -20),
            amountField.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            
            // Quick Amount Stack View
            quickAmountStackView.topAnchor.constraint(equalTo: amountContainerView.bottomAnchor, constant: 16),
            quickAmountStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            quickAmountStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            quickAmountStackView.heightAnchor.constraint(equalToConstant: 40),
            
            // Summary Container
            summaryContainerView.topAnchor.constraint(equalTo: quickAmountStackView.bottomAnchor, constant: 24),
            summaryContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            summaryContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Summary Title
            summaryTitleLabel.topAnchor.constraint(equalTo: summaryContainerView.topAnchor, constant: 16),
            summaryTitleLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryTitleLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            
            // Summary Amount
            summaryAmountLabel.topAnchor.constraint(equalTo: summaryTitleLabel.bottomAnchor, constant: 8),
            summaryAmountLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryAmountLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            
            // Summary Provider
            summaryProviderLabel.topAnchor.constraint(equalTo: summaryAmountLabel.bottomAnchor, constant: 4),
            summaryProviderLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryProviderLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            summaryProviderLabel.bottomAnchor.constraint(equalTo: summaryContainerView.bottomAnchor, constant: -16),
            
            // Pay Button
            payButton.topAnchor.constraint(equalTo: summaryContainerView.bottomAnchor, constant: 32),
            payButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            payButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            payButton.heightAnchor.constraint(equalToConstant: 52),
            
            // Spinner
            spinner.topAnchor.constraint(equalTo: payButton.bottomAnchor, constant: 20),
            spinner.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // Security Info View
            securityInfoView.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: 24),
            securityInfoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            securityInfoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            securityInfoView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            // Security Icon
            securityIconImageView.leadingAnchor.constraint(equalTo: securityInfoView.leadingAnchor, constant: 16),
            securityIconImageView.topAnchor.constraint(equalTo: securityInfoView.topAnchor, constant: 16),
            securityIconImageView.widthAnchor.constraint(equalToConstant: 20),
            securityIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Security Label
            securityLabel.leadingAnchor.constraint(equalTo: securityIconImageView.trailingAnchor, constant: 12),
            securityLabel.trailingAnchor.constraint(equalTo: securityInfoView.trailingAnchor, constant: -16),
            securityLabel.topAnchor.constraint(equalTo: securityInfoView.topAnchor, constant: 16),
            securityLabel.bottomAnchor.constraint(equalTo: securityInfoView.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupActions() {
        payButton.addTarget(self, action: #selector(onPay), for: .touchUpInside)
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupTextFieldDelegates() {
        amountField.delegate = self
        amountField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - Actions
    
    @objc private func onPay() {
        presenter.didTapPay(amountText: amountField.text ?? "")
    }
    
    @objc private func cancelTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func quickAmountTapped(_ sender: UIButton) {
        let amount = sender.tag
        amountField.text = "\(amount),00"
        
        // Add selection animation
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }
        
        // Update summary and validation
        textFieldDidChange(amountField)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let keyboardHeight = keyboardFrame.cgRectValue.height
        
        scrollView.contentInset.bottom = keyboardHeight
        scrollView.verticalScrollIndicatorInsets.bottom = keyboardHeight
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        if textField == amountField {
            formatAmount()
            updatePaymentSummary()
            validateForm()
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatAmount() {
        guard let text = amountField.text, !text.isEmpty else { return }
        
        let cleanText = text.replacingOccurrences(of: ",", with: ".")
        if let amount = Double(cleanText) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
            formatter.locale = Locale(identifier: "tr_TR")
            
            if let formatted = formatter.string(from: NSNumber(value: amount)) {
                amountField.text = formatted
            }
        }
    }
    
    private func updatePaymentSummary() {
        let hasAmount = !(amountField.text?.isEmpty ?? true)
        
        if hasAmount && (Double(amountField.text?.replacingOccurrences(of: ",", with: ".") ?? "0") ?? 0) > 0 {
            summaryAmountLabel.text = "Ödenecek Tutar: ₺\(amountField.text ?? "0,00")"
            summaryProviderLabel.text = "Fatura: \(bill.provider) - \(bill.subscriberNo)"
            
            UIView.animate(withDuration: 0.3) {
                self.summaryContainerView.isHidden = false
            }
        } else {
            UIView.animate(withDuration: 0.3) {
                self.summaryContainerView.isHidden = true
            }
        }
    }
    
    private func validateForm() {
        let text = amountField.text?.replacingOccurrences(of: ",", with: ".") ?? ""
        let amount = Double(text) ?? 0
        let isValid = amount > 0
        
        UIView.animate(withDuration: 0.2) {
            self.payButton.isEnabled = isValid
            self.payButton.alpha = isValid ? 1.0 : 0.6
            
            // Update amount container border
            if isValid {
                self.amountContainerView.layer.borderColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
                self.amountContainerView.layer.borderWidth = 2
            } else {
                self.amountContainerView.layer.borderColor = UIColor.systemGray5.cgColor
                self.amountContainerView.layer.borderWidth = 1
            }
        }
    }
    
    private func showSuccessAnimation(completion: @escaping () -> Void) {
        let successView = UIView()
        successView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        successView.alpha = 0
        
        let checkmarkContainer = UIView()
        checkmarkContainer.backgroundColor = .systemGreen
        checkmarkContainer.layer.cornerRadius = 35
        
        let checkmarkImageView = UIImageView()
        checkmarkImageView.image = UIImage(systemName: "checkmark")
        checkmarkImageView.tintColor = .white
        checkmarkImageView.contentMode = .scaleAspectFit
        
        let successLabel = UILabel()
        successLabel.text = "Ödeme Başarılı!"
        successLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        successLabel.textColor = .white
        successLabel.textAlignment = .center
        
        let detailLabel = UILabel()
        detailLabel.text = "\(bill.provider) faturanız ₺\(amountField.text ?? "") tutarında ödendi"
        detailLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        detailLabel.textColor = .white.withAlphaComponent(0.9)
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 2
        
        let billIconView = UIImageView()
        let (iconName, _, _) = getBillProviderInfo(for: bill.provider)
        billIconView.image = UIImage(systemName: iconName)
        billIconView.tintColor = .white.withAlphaComponent(0.7)
        billIconView.contentMode = .scaleAspectFit
        
        view.addSubview(successView)
        successView.addSubview(checkmarkContainer)
        checkmarkContainer.addSubview(checkmarkImageView)
        successView.addSubview(billIconView)
        successView.addSubview(successLabel)
        successView.addSubview(detailLabel)
        
        [successView, checkmarkContainer, checkmarkImageView, billIconView, successLabel, detailLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            successView.topAnchor.constraint(equalTo: view.topAnchor),
            successView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            successView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            successView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            checkmarkContainer.centerXAnchor.constraint(equalTo: successView.centerXAnchor),
            checkmarkContainer.centerYAnchor.constraint(equalTo: successView.centerYAnchor, constant: -80),
            checkmarkContainer.widthAnchor.constraint(equalToConstant: 70),
            checkmarkContainer.heightAnchor.constraint(equalToConstant: 70),
            
            checkmarkImageView.centerXAnchor.constraint(equalTo: checkmarkContainer.centerXAnchor),
            checkmarkImageView.centerYAnchor.constraint(equalTo: checkmarkContainer.centerYAnchor),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 32),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 32),
            
            billIconView.topAnchor.constraint(equalTo: checkmarkContainer.bottomAnchor, constant: 16),
            billIconView.centerXAnchor.constraint(equalTo: successView.centerXAnchor),
            billIconView.widthAnchor.constraint(equalToConstant: 24),
            billIconView.heightAnchor.constraint(equalToConstant: 24),
            
            successLabel.topAnchor.constraint(equalTo: billIconView.bottomAnchor, constant: 16),
            successLabel.leadingAnchor.constraint(equalTo: successView.leadingAnchor, constant: 40),
            successLabel.trailingAnchor.constraint(equalTo: successView.trailingAnchor, constant: -40),
            
            detailLabel.topAnchor.constraint(equalTo: successLabel.bottomAnchor, constant: 12),
            detailLabel.leadingAnchor.constraint(equalTo: successView.leadingAnchor, constant: 40),
            detailLabel.trailingAnchor.constraint(equalTo: successView.trailingAnchor, constant: -40)
        ])
        
        // Animation
        checkmarkContainer.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        billIconView.alpha = 0
        successLabel.alpha = 0
        detailLabel.alpha = 0
        
        UIView.animate(withDuration: 0.3, animations: {
            successView.alpha = 1.0
        }) { _ in
            UIView.animate(withDuration: 0.4, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, animations: {
                checkmarkContainer.transform = .identity
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.3, animations: {
                billIconView.alpha = 1.0
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.5, animations: {
                successLabel.alpha = 1.0
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.7, animations: {
                detailLabel.alpha = 1.0
            }) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    UIView.animate(withDuration: 0.3, animations: {
                        successView.alpha = 0
                    }) { _ in
                        successView.removeFromSuperview()
                        completion()
                    }
                }
            }
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - BillPayViewProtocol

extension BillPayViewController {
    
    func setLoading(_ loading: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if loading {
                self.spinner.startAnimating()
                self.payButton.isEnabled = false
                self.payButton.alpha = 0.6
                self.payButton.setTitle("Ödeme Yapılıyor...", for: .normal)
            } else {
                self.spinner.stopAnimating()
                self.payButton.setTitle("Fatura Öde", for: .normal)
                self.validateForm() // Restore button state
            }
            
            self.view.isUserInteractionEnabled = !loading
            
            // Disable form fields during loading
            self.amountField.isEnabled = !loading
            self.amountField.alpha = loading ? 0.6 : 1.0
            
            // Disable quick amount buttons
            self.quickAmountStackView.arrangedSubviews.forEach { button in
                button.isUserInteractionEnabled = !loading
                button.alpha = loading ? 0.6 : 1.0
            }
        }
    }
    
    func showError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let alert = UIAlertController(title: "Ödeme Hatası", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            self.present(alert, animated: true)
            
            // Add haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func closeWithSuccess() {
        DispatchQueue.main.async { [weak self] in
            // Add success haptic feedback
            let notificationFeedback = UINotificationFeedbackGenerator()
            notificationFeedback.notificationOccurred(.success)
            
            // Show success animation before closing
            self?.showSuccessAnimation {
                self?.navigationController?.popViewController(animated: true)
            }
        }
    }
}

// MARK: - UITextFieldDelegate

extension BillPayViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == amountField {
            textField.resignFirstResponder()
            if payButton.isEnabled {
                onPay()
            }
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == amountField {
            UIView.animate(withDuration: 0.2) {
                self.amountContainerView.layer.borderColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
                self.amountContainerView.layer.borderWidth = 2
                self.amountContainerView.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.05)
            }
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == amountField {
            // validateForm will handle the border color based on validity
            validateForm()
            
            if !payButton.isEnabled {
                UIView.animate(withDuration: 0.2) {
                    self.amountContainerView.backgroundColor = .systemGray6
                }
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // For amount field, handle decimal input
        if textField == amountField {
            let currentText = textField.text ?? ""
            let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
            
            // Allow only numbers and decimal separator
            let allowedCharacters = CharacterSet(charactersIn: "0123456789.,")
            let characterSet = CharacterSet(charactersIn: string)
            
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            
            // Check decimal places
            let components = newText.components(separatedBy: CharacterSet(charactersIn: ".,"))
            if components.count > 2 {
                return false
            }
            
            if components.count == 2 && components[1].count > 2 {
                return false
            }
            
            // Limit to reasonable amount (e.g., max 6 digits before decimal)
            if components.count > 0 && components[0].count > 6 {
                return false
            }
        }
        
        return true
    }
}
