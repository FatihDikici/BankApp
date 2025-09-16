//
//  TransferViewController.swift
//  bankaVIPER
//
//  Created by MB-BTMC001 on 3.09.2025.
//

import UIKit

class TransferViewController: UIViewController {
    
    var presenter: TransferPresenterProtocol?
    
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
    
    private let iconContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 35
        return view
    }()
    
    private let headerIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "paperplane.fill")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Para Transferi"
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "IBAN ile güvenli ve hızlı para transferi yapın"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // Form Section
    private let formContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    // IBAN Field
    private let ibanContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let ibanIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "creditcard")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let ibanField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "TR ile başlayan IBAN numarasını giriniz"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.autocapitalizationType = .allCharacters
        textField.keyboardType = .asciiCapable
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        return textField
    }()
    
    private let ibanValidationLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.isHidden = true
        return label
    }()
    
    // Amount Field
    private let amountContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let currencyLabel: UILabel = {
        let label = UILabel()
        label.text = "₺"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let amountField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "0,00"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.keyboardType = .decimalPad
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        textField.textAlignment = .right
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
    
    // Note Field
    private let noteContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let noteIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "note.text")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let noteField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Açıklama (opsiyonel)"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        return textField
    }()
    
    // Transfer Summary
    private let summaryContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.1)
        view.layer.cornerRadius = 12
        view.isHidden = true
        return view
    }()
    
    private let summaryTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Transfer Özeti"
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
    
    private let summaryIbanLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        return label
    }()
    
    // Submit Button
    private let submitButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Transfer Yap", for: .normal)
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
    
    private let activity: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    // Info Section
    private let infoContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.1)
        view.layer.cornerRadius = 12
        return view
    }()
    
    private let infoIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "exclamationmark.triangle.fill")
        imageView.tintColor = UIColor.systemYellow
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let infoLabel: UILabel = {
        let label = UILabel()
        label.text = "Transfer işlemi geri alınamaz. Lütfen bilgileri dikkatli kontrol edin."
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.systemYellow
        label.numberOfLines = 0
        return label
    }()
    
    private let quickAmounts = [100, 250, 500, 1000]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        setupTextFieldDelegates()
        setupKeyboardObservers()
        presenter?.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        setupScrollView()
        setupHeader()
        setupForm()
        setupQuickAmountButtons()
        setupSummary()
        setupInfoSection()
        setupConstraints()
        
        // Add gradient to icon after view loads
        DispatchQueue.main.async { [weak self] in
            self?.setupHeaderGradient()
        }
    }
    
    private func setupNavigationBar() {
        title = ""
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
        headerContainerView.addSubview(iconContainerView)
        iconContainerView.addSubview(headerIconImageView)
        headerContainerView.addSubview(titleLabel)
        headerContainerView.addSubview(subtitleLabel)
        
        [headerContainerView, iconContainerView, headerIconImageView,
         titleLabel, subtitleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    private func setupForm() {
        contentView.addSubview(formContainerView)
        
        // IBAN
        formContainerView.addSubview(ibanContainerView)
        ibanContainerView.addSubview(ibanIconImageView)
        ibanContainerView.addSubview(ibanField)
        formContainerView.addSubview(ibanValidationLabel)
        
        // Amount
        formContainerView.addSubview(amountContainerView)
        amountContainerView.addSubview(currencyLabel)
        amountContainerView.addSubview(amountField)
        
        // Note
        formContainerView.addSubview(noteContainerView)
        noteContainerView.addSubview(noteIconImageView)
        noteContainerView.addSubview(noteField)
        
        // Submit Button
        formContainerView.addSubview(submitButton)
        formContainerView.addSubview(activity)
        
        [formContainerView, ibanContainerView, ibanIconImageView, ibanField,
         ibanValidationLabel, amountContainerView, currencyLabel, amountField,
         noteContainerView, noteIconImageView, noteField, submitButton, activity].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupQuickAmountButtons() {
        formContainerView.addSubview(quickAmountStackView)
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
    
    private func setupSummary() {
        formContainerView.addSubview(summaryContainerView)
        summaryContainerView.addSubview(summaryTitleLabel)
        summaryContainerView.addSubview(summaryAmountLabel)
        summaryContainerView.addSubview(summaryIbanLabel)
        
        [summaryContainerView, summaryTitleLabel, summaryAmountLabel, summaryIbanLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupInfoSection() {
        contentView.addSubview(infoContainerView)
        infoContainerView.addSubview(infoIconImageView)
        infoContainerView.addSubview(infoLabel)
        
        [infoContainerView, infoIconImageView, infoLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupHeaderGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor,
            UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = iconContainerView.bounds
        gradientLayer.cornerRadius = 35
        
        iconContainerView.layer.insertSublayer(gradientLayer, at: 0)
        headerIconImageView.tintColor = .white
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
            
            // Icon Container
            iconContainerView.topAnchor.constraint(equalTo: headerContainerView.topAnchor),
            iconContainerView.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            iconContainerView.widthAnchor.constraint(equalToConstant: 70),
            iconContainerView.heightAnchor.constraint(equalToConstant: 70),
            
            // Header Icon
            headerIconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            headerIconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            headerIconImageView.widthAnchor.constraint(equalToConstant: 32),
            headerIconImageView.heightAnchor.constraint(equalToConstant: 32),
            
            // Title Label
            titleLabel.topAnchor.constraint(equalTo: iconContainerView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor),
            
            // Subtitle Label
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(equalTo: headerContainerView.bottomAnchor),
            
            // Form Container
            formContainerView.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 32),
            formContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            formContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // IBAN Container
            ibanContainerView.topAnchor.constraint(equalTo: formContainerView.topAnchor, constant: 24),
            ibanContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            ibanContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            ibanContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // IBAN Icon
            ibanIconImageView.leadingAnchor.constraint(equalTo: ibanContainerView.leadingAnchor, constant: 16),
            ibanIconImageView.centerYAnchor.constraint(equalTo: ibanContainerView.centerYAnchor),
            ibanIconImageView.widthAnchor.constraint(equalToConstant: 20),
            ibanIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // IBAN Field
            ibanField.leadingAnchor.constraint(equalTo: ibanIconImageView.trailingAnchor, constant: 12),
            ibanField.trailingAnchor.constraint(equalTo: ibanContainerView.trailingAnchor, constant: -16),
            ibanField.centerYAnchor.constraint(equalTo: ibanContainerView.centerYAnchor),
            
            // IBAN Validation Label
            ibanValidationLabel.topAnchor.constraint(equalTo: ibanContainerView.bottomAnchor, constant: 4),
            ibanValidationLabel.leadingAnchor.constraint(equalTo: ibanContainerView.leadingAnchor, constant: 16),
            ibanValidationLabel.trailingAnchor.constraint(equalTo: ibanContainerView.trailingAnchor, constant: -16),
            
            // Amount Container
            amountContainerView.topAnchor.constraint(equalTo: ibanValidationLabel.bottomAnchor, constant: 16),
            amountContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            amountContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            amountContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // Currency Label
            currencyLabel.leadingAnchor.constraint(equalTo: amountContainerView.leadingAnchor, constant: 16),
            currencyLabel.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            
            // Amount Field
            amountField.leadingAnchor.constraint(equalTo: currencyLabel.trailingAnchor, constant: 8),
            amountField.trailingAnchor.constraint(equalTo: amountContainerView.trailingAnchor, constant: -16),
            amountField.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            
            // Quick Amount Stack View
            quickAmountStackView.topAnchor.constraint(equalTo: amountContainerView.bottomAnchor, constant: 12),
            quickAmountStackView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            quickAmountStackView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            quickAmountStackView.heightAnchor.constraint(equalToConstant: 36),
            
            // Note Container
            noteContainerView.topAnchor.constraint(equalTo: quickAmountStackView.bottomAnchor, constant: 16),
            noteContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            noteContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            noteContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // Note Icon
            noteIconImageView.leadingAnchor.constraint(equalTo: noteContainerView.leadingAnchor, constant: 16),
            noteIconImageView.centerYAnchor.constraint(equalTo: noteContainerView.centerYAnchor),
            noteIconImageView.widthAnchor.constraint(equalToConstant: 20),
            noteIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Note Field
            noteField.leadingAnchor.constraint(equalTo: noteIconImageView.trailingAnchor, constant: 12),
            noteField.trailingAnchor.constraint(equalTo: noteContainerView.trailingAnchor, constant: -16),
            noteField.centerYAnchor.constraint(equalTo: noteContainerView.centerYAnchor),
            
            // Summary Container
            summaryContainerView.topAnchor.constraint(equalTo: noteContainerView.bottomAnchor, constant: 16),
            summaryContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            summaryContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            
            // Summary Title
            summaryTitleLabel.topAnchor.constraint(equalTo: summaryContainerView.topAnchor, constant: 16),
            summaryTitleLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryTitleLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            
            // Summary Amount
            summaryAmountLabel.topAnchor.constraint(equalTo: summaryTitleLabel.bottomAnchor, constant: 8),
            summaryAmountLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryAmountLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            
            // Summary IBAN
            summaryIbanLabel.topAnchor.constraint(equalTo: summaryAmountLabel.bottomAnchor, constant: 4),
            summaryIbanLabel.leadingAnchor.constraint(equalTo: summaryContainerView.leadingAnchor, constant: 16),
            summaryIbanLabel.trailingAnchor.constraint(equalTo: summaryContainerView.trailingAnchor, constant: -16),
            summaryIbanLabel.bottomAnchor.constraint(equalTo: summaryContainerView.bottomAnchor, constant: -16),
            
            // Submit Button
            submitButton.topAnchor.constraint(equalTo: summaryContainerView.bottomAnchor, constant: 32),
            submitButton.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            submitButton.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            submitButton.heightAnchor.constraint(equalToConstant: 52),
            
            // Activity Spinner
            activity.topAnchor.constraint(equalTo: submitButton.bottomAnchor, constant: 20),
            activity.centerXAnchor.constraint(equalTo: formContainerView.centerXAnchor),
            activity.bottomAnchor.constraint(equalTo: formContainerView.bottomAnchor, constant: -24),
            
            // Info Container
            infoContainerView.topAnchor.constraint(equalTo: formContainerView.bottomAnchor, constant: 24),
            infoContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            infoContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            infoContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            // Info Icon
            infoIconImageView.leadingAnchor.constraint(equalTo: infoContainerView.leadingAnchor, constant: 16),
            infoIconImageView.topAnchor.constraint(equalTo: infoContainerView.topAnchor, constant: 16),
            infoIconImageView.widthAnchor.constraint(equalToConstant: 20),
            infoIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Info Label
            infoLabel.leadingAnchor.constraint(equalTo: infoIconImageView.trailingAnchor, constant: 12),
            infoLabel.trailingAnchor.constraint(equalTo: infoContainerView.trailingAnchor, constant: -16),
            infoLabel.topAnchor.constraint(equalTo: infoContainerView.topAnchor, constant: 16),
            infoLabel.bottomAnchor.constraint(equalTo: infoContainerView.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupActions() {
        submitButton.addTarget(self, action: #selector(onSubmit), for: .touchUpInside)
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    @objc private func onSubmit(){
        presenter?.didTapSubmit(iban: ibanField.text ?? "", amountText: amountField.text ?? "" , note: noteField.text ?? "")
        
    }

    
    private func setupTextFieldDelegates() {
        ibanField.delegate = self
        amountField.delegate = self
        noteField.delegate = self
        
        // Add text change observers
        ibanField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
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
    
    @objc private func cancelTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func quickAmountTapped(_ sender: UIButton) {
        let amount = sender.tag
        amountField.text = "\(amount)"
        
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
        if textField == ibanField {
            validateIBAN()
        } else if textField == amountField {
            formatAmount()
        }
        
        updateTransferSummary()
        validateForm()
    }
    
    // MARK: - Helper Methods
    
    private func validateIBAN() {
        guard let iban = ibanField.text, !iban.isEmpty else {
            hideIBANValidation()
            return
        }
        
        let cleanIBAN = iban.replacingOccurrences(of: " ", with: "").uppercased()
        
        if cleanIBAN.count < 26 {
            showIBANValidation(message: "IBAN numarası çok kısa", isValid: false)
        } else if !cleanIBAN.hasPrefix("TR") {
            showIBANValidation(message: "IBAN TR ile başlamalıdır", isValid: false)
        } else if cleanIBAN.count > 26 {
            showIBANValidation(message: "IBAN numarası çok uzun", isValid: false)
        } else {
            // Basic IBAN format check
            let ibanPattern = "^TR[0-9]{24}$"
            let regex = try? NSRegularExpression(pattern: ibanPattern)
            let range = NSRange(location: 0, length: cleanIBAN.count)
            
            if regex?.firstMatch(in: cleanIBAN, options: [], range: range) != nil {
                showIBANValidation(message: "IBAN geçerli ✓", isValid: true)
            } else {
                showIBANValidation(message: "Geçersiz IBAN formatı", isValid: false)
            }
        }
        
        // Format IBAN with spaces
        if cleanIBAN.count <= 26 {
            let formatted = formatIBANWithSpaces(cleanIBAN)
            if formatted != iban {
                ibanField.text = formatted
            }
        }
    }
    
    private func formatIBANWithSpaces(_ iban: String) -> String {
        var result = ""
        for (index, char) in iban.enumerated() {
            if index > 0 && index % 4 == 0 {
                result += " "
            }
            result += String(char)
        }
        return result
    }
    
    private func showIBANValidation(message: String, isValid: Bool) {
        ibanValidationLabel.text = message
        ibanValidationLabel.textColor = isValid ? .systemGreen : .systemRed
        ibanValidationLabel.isHidden = false
        
        // Update border color
        ibanContainerView.layer.borderColor = isValid ?
            UIColor.systemGreen.cgColor :
            UIColor.systemRed.cgColor
        ibanContainerView.layer.borderWidth = 2
    }
    
    private func hideIBANValidation() {
        ibanValidationLabel.isHidden = true
        ibanContainerView.layer.borderColor = UIColor.systemGray5.cgColor
        ibanContainerView.layer.borderWidth = 1
    }
    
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
    
    private func updateTransferSummary() {
        let hasIBAN = !(ibanField.text?.isEmpty ?? true)
        let hasAmount = !(amountField.text?.isEmpty ?? true)
        
        if hasIBAN && hasAmount {
            summaryAmountLabel.text = "Tutar: ₺\(amountField.text ?? "0")"
            summaryIbanLabel.text = "Alıcı IBAN: \(ibanField.text ?? "")"
            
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
        let hasValidIBAN = !(ibanField.text?.isEmpty ?? true) &&
                          ibanValidationLabel.textColor == .systemGreen
        let hasAmount = !(amountField.text?.isEmpty ?? true)
        
        let isValid = hasValidIBAN && hasAmount
        
        UIView.animate(withDuration: 0.2) {
            self.submitButton.isEnabled = isValid
            self.submitButton.alpha = isValid ? 1.0 : 0.6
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
        successLabel.text = "Transfer Başarılı!"
        successLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        successLabel.textColor = .white
        successLabel.textAlignment = .center
        
        let detailLabel = UILabel()
        detailLabel.text = "₺\(amountField.text ?? "") tutarında transfer işlemi tamamlandı"
        detailLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        detailLabel.textColor = .white.withAlphaComponent(0.9)
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 2
        
        view.addSubview(successView)
        successView.addSubview(checkmarkContainer)
        checkmarkContainer.addSubview(checkmarkImageView)
        successView.addSubview(successLabel)
        successView.addSubview(detailLabel)
        
        [successView, checkmarkContainer, checkmarkImageView, successLabel, detailLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            successView.topAnchor.constraint(equalTo: view.topAnchor),
            successView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            successView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            successView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            checkmarkContainer.centerXAnchor.constraint(equalTo: successView.centerXAnchor),
            checkmarkContainer.centerYAnchor.constraint(equalTo: successView.centerYAnchor, constant: -60),
            checkmarkContainer.widthAnchor.constraint(equalToConstant: 70),
            checkmarkContainer.heightAnchor.constraint(equalToConstant: 70),
            
            checkmarkImageView.centerXAnchor.constraint(equalTo: checkmarkContainer.centerXAnchor),
            checkmarkImageView.centerYAnchor.constraint(equalTo: checkmarkContainer.centerYAnchor),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 32),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 32),
            
            successLabel.topAnchor.constraint(equalTo: checkmarkContainer.bottomAnchor, constant: 24),
            successLabel.leadingAnchor.constraint(equalTo: successView.leadingAnchor, constant: 40),
            successLabel.trailingAnchor.constraint(equalTo: successView.trailingAnchor, constant: -40),
            
            detailLabel.topAnchor.constraint(equalTo: successLabel.bottomAnchor, constant: 12),
            detailLabel.leadingAnchor.constraint(equalTo: successView.leadingAnchor, constant: 40),
            detailLabel.trailingAnchor.constraint(equalTo: successView.trailingAnchor, constant: -40)
        ])
        
        // Animation
        checkmarkContainer.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        successLabel.alpha = 0
        detailLabel.alpha = 0
        
        UIView.animate(withDuration: 0.3, animations: {
            successView.alpha = 1.0
        }) { _ in
            UIView.animate(withDuration: 0.4, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, animations: {
                checkmarkContainer.transform = .identity
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.3, animations: {
                successLabel.alpha = 1.0
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.5, animations: {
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

// MARK: - TransferViewProtocol

extension TransferViewController: TransferViewProtocol {
    
    func setLoading(_ loading: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if loading {
                self.activity.startAnimating()
                self.submitButton.isEnabled = false
                self.submitButton.alpha = 0.6
                self.submitButton.setTitle("Transfer Yapılıyor...", for: .normal)
            } else {
                self.activity.stopAnimating()
                self.submitButton.setTitle("Transfer Yap", for: .normal)
                self.validateForm()
            }
            
            self.view.isUserInteractionEnabled = !loading
            
            [self.ibanField, self.amountField, self.noteField].forEach { field in
                field.isEnabled = !loading
                field.alpha = loading ? 0.6 : 1.0
            }
            
            self.quickAmountStackView.arrangedSubviews.forEach { button in
                button.isUserInteractionEnabled = !loading
                button.alpha = loading ? 0.6 : 1.0
            }
        }
    }
    
    func showError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let alert = UIAlertController(title: "Transfer Hatası", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            self.present(alert, animated: true)
            
            // Add haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func showSuccessAndClose() {
        DispatchQueue.main.async { [weak self] in
            // Add success haptic feedback
            let notificationFeedback = UINotificationFeedbackGenerator()
            notificationFeedback.notificationOccurred(.success)
            
            self?.showSuccessAnimation {
                self?.navigationController?.popViewController(animated: true)
            }
        }
    }
}


extension TransferViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case ibanField:
            amountField.becomeFirstResponder()
        case amountField:
            noteField.becomeFirstResponder()
        case noteField:
            textField.resignFirstResponder()
            if submitButton.isEnabled {
                onSubmit()
            }
        default:
            textField.resignFirstResponder()
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let containerView: UIView
        
        switch textField {
        case ibanField:
            containerView = ibanContainerView
        case amountField:
            containerView = amountContainerView
        case noteField:
            containerView = noteContainerView
        default:
            return
        }
        
        // Skip animation if already validated (for IBAN)
        if textField == ibanField && !ibanValidationLabel.isHidden {
            return
        }
        
        UIView.animate(withDuration: 0.2) {
            containerView.layer.borderColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
            containerView.layer.borderWidth = 2
            containerView.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.05)
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        let containerView: UIView
        
        switch textField {
        case ibanField:
            containerView = ibanContainerView
        case amountField:
            containerView = amountContainerView
        case noteField:
            containerView = noteContainerView
        default:
            return
        }
        
        if textField == ibanField && !ibanValidationLabel.isHidden {
            return
        }
        
        UIView.animate(withDuration: 0.2) {
            containerView.layer.borderColor = UIColor.systemGray5.cgColor
            containerView.layer.borderWidth = 1
            containerView.backgroundColor = .systemGray6
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // For amount field, handle decimal input
        if textField == amountField {
            let currentText = textField.text ?? ""
            let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
            let allowedCharacters = CharacterSet(charactersIn: "0123456789.,")
            let characterSet = CharacterSet(charactersIn: string)
            
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            
            let components = newText.components(separatedBy: CharacterSet(charactersIn: ".,"))
            if components.count > 2 {
                return false
            }
            
            if components.count == 2 && components[1].count > 2 {
                return false
            }
        }
        
        if textField == ibanField {
            let currentText = textField.text ?? ""
            let newText = (currentText as NSString).replacingCharacters(in: range, with: string.uppercased())
            let cleanText = newText.replacingOccurrences(of: " ", with: "")
            
            if cleanText.count > 26 {
                return false
            }
        }
        
        return true
    }
}

