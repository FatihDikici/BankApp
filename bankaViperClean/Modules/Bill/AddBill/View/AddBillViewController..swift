//
//  AddBillViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 5.09.2025.
//

import Foundation
import UIKit

final class AddBillViewController: UIViewController, AddBillViewProtocol {
    var presenter: AddBillPresenterProtocol!
    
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
        view.backgroundColor = .systemBackground
        return view
    }()
    
    private let iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.1)
        view.layer.cornerRadius = 35
        return view
    }()
    
    private let headerIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "doc.text.fill")
        imageView.tintColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Fatura Ekle"
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Fatura bilgilerinizi girerek otomatik ödeme kurabilirsiniz"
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
    
    // Provider Field
    private let providerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let providerIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "building.2")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let providerField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Sağlayıcı Seçiniz"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        return textField
    }()
    
    private let providerDropdownButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.down"), for: .normal)
        button.tintColor = .systemGray
        return button
    }()
    
    // Subscriber Field
    private let subscriberContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let subscriberIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "number")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let subscriberField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Abone Numaranızı Giriniz"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.borderStyle = .none
        textField.keyboardType = .numberPad
        textField.backgroundColor = .clear
        return textField
    }()
    
    // Nickname Field
    private let nicknameContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let nicknameIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "tag")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let nicknameField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Takma Ad (Opsiyonel)"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        return textField
    }()
    
    // Provider Selection Options
    private let providerOptionsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.isHidden = true
        return stackView
    }()
    
    // Save Button
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Fatura Ekle", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 14
        button.layer.shadowColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    private let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    // Info Section
    private let infoContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 0.1)
        view.layer.cornerRadius = 12
        return view
    }()
    
    private let infoIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "info.circle.fill")
        imageView.tintColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let infoLabel: UILabel = {
        let label = UILabel()
        label.text = "Faturanızı ekledikten sonra otomatik ödeme seçeneğini aktifleştirebilirsiniz."
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        label.numberOfLines = 0
        return label
    }()
    
    private let providers = [
        ("Elektrik", "bolt.fill", "⚡"),
        ("Su", "drop.fill", "💧"),
        ("Doğalgaz", "flame.fill", "🔥"),
        ("İnternet", "wifi", "📶"),
        ("Telefon", "phone.fill", "📞"),
        ("Diğer", "ellipsis.circle.fill", "🏢")
    ]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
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
        setupForm()
        setupProviderOptions()
        setupInfoSection()
        setupConstraints()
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
        
        // Provider
        formContainerView.addSubview(providerContainerView)
        providerContainerView.addSubview(providerIconImageView)
        providerContainerView.addSubview(providerField)
        providerContainerView.addSubview(providerDropdownButton)
        
        // Subscriber
        formContainerView.addSubview(subscriberContainerView)
        subscriberContainerView.addSubview(subscriberIconImageView)
        subscriberContainerView.addSubview(subscriberField)
        
        // Nickname
        formContainerView.addSubview(nicknameContainerView)
        nicknameContainerView.addSubview(nicknameIconImageView)
        nicknameContainerView.addSubview(nicknameField)
        
        // Save Button
        formContainerView.addSubview(saveButton)
        formContainerView.addSubview(spinner)
        
        [formContainerView, providerContainerView, providerIconImageView,
         providerField, providerDropdownButton, subscriberContainerView,
         subscriberIconImageView, subscriberField, nicknameContainerView,
         nicknameIconImageView, nicknameField, saveButton, spinner].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }
    
    private func setupProviderOptions() {
        contentView.addSubview(providerOptionsStackView)
        providerOptionsStackView.translatesAutoresizingMaskIntoConstraints = false
        
        providers.forEach { title, iconName, emoji in
            let optionView = createProviderOptionView(title: title, iconName: iconName, emoji: emoji)
            providerOptionsStackView.addArrangedSubview(optionView)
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
    
    private func createProviderOptionView(title: String, iconName: String, emoji: String) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.systemGray5.cgColor
        
        let emojiLabel = UILabel()
        emojiLabel.text = emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 24)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        
        let chevronImageView = UIImageView()
        chevronImageView.image = UIImage(systemName: "chevron.right")
        chevronImageView.tintColor = .systemGray3
        chevronImageView.contentMode = .scaleAspectFit
        
        containerView.addSubview(emojiLabel)
        containerView.addSubview(titleLabel)
        containerView.addSubview(chevronImageView)
        
        [emojiLabel, titleLabel, chevronImageView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            containerView.heightAnchor.constraint(equalToConstant: 60),
            
            emojiLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            emojiLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: chevronImageView.leadingAnchor, constant: -8),
            
            chevronImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            chevronImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 12),
            chevronImageView.heightAnchor.constraint(equalToConstant: 12)
        ])
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(providerOptionTapped(_:)))
        containerView.addGestureRecognizer(tapGesture)
        containerView.isUserInteractionEnabled = true
        containerView.tag = providers.firstIndex(where: { $0.0 == title }) ?? 0
        
        return containerView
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
            
            // Provider Container
            providerContainerView.topAnchor.constraint(equalTo: formContainerView.topAnchor, constant: 24),
            providerContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            providerContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            providerContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // Provider Icon
            providerIconImageView.leadingAnchor.constraint(equalTo: providerContainerView.leadingAnchor, constant: 16),
            providerIconImageView.centerYAnchor.constraint(equalTo: providerContainerView.centerYAnchor),
            providerIconImageView.widthAnchor.constraint(equalToConstant: 20),
            providerIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Provider Field
            providerField.leadingAnchor.constraint(equalTo: providerIconImageView.trailingAnchor, constant: 12),
            providerField.trailingAnchor.constraint(equalTo: providerDropdownButton.leadingAnchor, constant: -8),
            providerField.centerYAnchor.constraint(equalTo: providerContainerView.centerYAnchor),
            
            // Provider Dropdown Button
            providerDropdownButton.trailingAnchor.constraint(equalTo: providerContainerView.trailingAnchor, constant: -16),
            providerDropdownButton.centerYAnchor.constraint(equalTo: providerContainerView.centerYAnchor),
            providerDropdownButton.widthAnchor.constraint(equalToConstant: 20),
            providerDropdownButton.heightAnchor.constraint(equalToConstant: 20),
            
            // Provider Options Stack View
            providerOptionsStackView.topAnchor.constraint(equalTo: providerContainerView.bottomAnchor, constant: 8),
            providerOptionsStackView.leadingAnchor.constraint(equalTo: providerContainerView.leadingAnchor),
            providerOptionsStackView.trailingAnchor.constraint(equalTo: providerContainerView.trailingAnchor),
            
            // Subscriber Container
            subscriberContainerView.topAnchor.constraint(equalTo: providerOptionsStackView.bottomAnchor, constant: 16),
            subscriberContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            subscriberContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            subscriberContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // Subscriber Icon
            subscriberIconImageView.leadingAnchor.constraint(equalTo: subscriberContainerView.leadingAnchor, constant: 16),
            subscriberIconImageView.centerYAnchor.constraint(equalTo: subscriberContainerView.centerYAnchor),
            subscriberIconImageView.widthAnchor.constraint(equalToConstant: 20),
            subscriberIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Subscriber Field
            subscriberField.leadingAnchor.constraint(equalTo: subscriberIconImageView.trailingAnchor, constant: 12),
            subscriberField.trailingAnchor.constraint(equalTo: subscriberContainerView.trailingAnchor, constant: -16),
            subscriberField.centerYAnchor.constraint(equalTo: subscriberContainerView.centerYAnchor),
            
            // Nickname Container
            nicknameContainerView.topAnchor.constraint(equalTo: subscriberContainerView.bottomAnchor, constant: 16),
            nicknameContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            nicknameContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            nicknameContainerView.heightAnchor.constraint(equalToConstant: 56),
            
            // Nickname Icon
            nicknameIconImageView.leadingAnchor.constraint(equalTo: nicknameContainerView.leadingAnchor, constant: 16),
            nicknameIconImageView.centerYAnchor.constraint(equalTo: nicknameContainerView.centerYAnchor),
            nicknameIconImageView.widthAnchor.constraint(equalToConstant: 20),
            nicknameIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            // Nickname Field
            nicknameField.leadingAnchor.constraint(equalTo: nicknameIconImageView.trailingAnchor, constant: 12),
            nicknameField.trailingAnchor.constraint(equalTo: nicknameContainerView.trailingAnchor, constant: -16),
            nicknameField.centerYAnchor.constraint(equalTo: nicknameContainerView.centerYAnchor),
            
            // Save Button
            saveButton.topAnchor.constraint(equalTo: nicknameContainerView.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 52),
            
            // Spinner
            spinner.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 20),
            spinner.centerXAnchor.constraint(equalTo: formContainerView.centerXAnchor),
            spinner.bottomAnchor.constraint(equalTo: formContainerView.bottomAnchor, constant: -24),
            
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
        saveButton.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        providerDropdownButton.addTarget(self, action: #selector(toggleProviderOptions), for: .touchUpInside)
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupTextFieldDelegates() {
        providerField.delegate = self
        subscriberField.delegate = self
        nicknameField.delegate = self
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
    
    @objc private func onSave() {
        presenter.didTapSave(
            provider: providerField.text ?? "",
            subscriberNo: subscriberField.text ?? "",
            nickname: nicknameField.text
        )
    }
    
    @objc private func cancelTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func toggleProviderOptions() {
        UIView.animate(withDuration: 0.3, animations: {
            self.providerOptionsStackView.isHidden.toggle()
            self.providerDropdownButton.transform = self.providerOptionsStackView.isHidden ?
                .identity : CGAffineTransform(rotationAngle: .pi)
        })
    }
    
    @objc private func providerOptionTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view else { return }
        let selectedProvider = providers[view.tag]
        
        providerField.text = selectedProvider.0
        toggleProviderOptions()
        
        // Update icon based on selection
        providerIconImageView.image = UIImage(systemName: selectedProvider.1)
        
      
        subscriberField.becomeFirstResponder()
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
    
    func setLoading(_ loading: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if loading {
                self.spinner.startAnimating()
                self.saveButton.isEnabled = false
                self.saveButton.alpha = 0.6
                self.saveButton.setTitle("Kaydediliyor...", for: .normal)
            } else {
                self.spinner.stopAnimating()
                self.saveButton.isEnabled = true
                self.saveButton.alpha = 1.0
                self.saveButton.setTitle("Fatura Ekle", for: .normal)
            }
            
            self.view.isUserInteractionEnabled = !loading
            
            // Disable form fields during loading
            [self.providerField, self.subscriberField, self.nicknameField].forEach { field in
                field.isEnabled = !loading
                field.alpha = loading ? 0.6 : 1.0
            }
        }
    }
    
    func showError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let alert = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Tamam", style: .default))
            self.present(alert, animated: true)
            
            // Add haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func close() {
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
        successLabel.text = "Fatura Başarıyla Eklendi!"
        successLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        successLabel.textColor = .white
        successLabel.textAlignment = .center
        
        view.addSubview(successView)
        successView.addSubview(checkmarkContainer)
        checkmarkContainer.addSubview(checkmarkImageView)
        successView.addSubview(successLabel)
        
        [successView, checkmarkContainer, checkmarkImageView, successLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            successView.topAnchor.constraint(equalTo: view.topAnchor),
            successView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            successView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            successView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            checkmarkContainer.centerXAnchor.constraint(equalTo: successView.centerXAnchor),
            checkmarkContainer.centerYAnchor.constraint(equalTo: successView.centerYAnchor, constant: -30),
            checkmarkContainer.widthAnchor.constraint(equalToConstant: 70),
            checkmarkContainer.heightAnchor.constraint(equalToConstant: 70),
            
            checkmarkImageView.centerXAnchor.constraint(equalTo: checkmarkContainer.centerXAnchor),
            checkmarkImageView.centerYAnchor.constraint(equalTo: checkmarkContainer.centerYAnchor),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 32),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 32),
            
            successLabel.topAnchor.constraint(equalTo: checkmarkContainer.bottomAnchor, constant: 20),
            successLabel.leadingAnchor.constraint(equalTo: successView.leadingAnchor, constant: 40),
            successLabel.trailingAnchor.constraint(equalTo: successView.trailingAnchor, constant: -40)
        ])
        
        // Animation
        checkmarkContainer.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        successLabel.alpha = 0
        
        UIView.animate(withDuration: 0.3, animations: {
            successView.alpha = 1.0
        }) { _ in
            UIView.animate(withDuration: 0.4, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, animations: {
                checkmarkContainer.transform = .identity
            })
            
            UIView.animate(withDuration: 0.3, delay: 0.3, animations: {
                successLabel.alpha = 1.0
            }) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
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
    
    private func validateForm() -> Bool {
        var isValid = true
        
        // Reset border colors
        [providerContainerView, subscriberContainerView].forEach { container in
            container.layer.borderColor = UIColor.systemGray5.cgColor
            container.layer.borderWidth = 1
        }
        
        // Validate provider
        if providerField.text?.isEmpty ?? true {
            providerContainerView.layer.borderColor = UIColor.systemRed.cgColor
            providerContainerView.layer.borderWidth = 2
            isValid = false
        }
        
        // Validate subscriber number
        if subscriberField.text?.isEmpty ?? true {
            subscriberContainerView.layer.borderColor = UIColor.systemRed.cgColor
            subscriberContainerView.layer.borderWidth = 2
            isValid = false
        }
        
        if !isValid {
            let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
            animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
            animation.duration = 0.6
            animation.values = [-20.0, 20.0, -20.0, 20.0, -10.0, 10.0, -5.0, 5.0, 0.0]
            
            if providerField.text?.isEmpty ?? true {
                providerContainerView.layer.add(animation, forKey: "shake")
            }
            if subscriberField.text?.isEmpty ?? true {
                subscriberContainerView.layer.add(animation, forKey: "shake")
            }
            
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
        
        return isValid
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension AddBillViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case providerField:
            if providerField.text?.isEmpty ?? true {
                toggleProviderOptions()
            } else {
                subscriberField.becomeFirstResponder()
            }
        case subscriberField:
            nicknameField.becomeFirstResponder()
        case nicknameField:
            textField.resignFirstResponder()
            if validateForm() {
                onSave()
            }
        default:
            textField.resignFirstResponder()
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let containerView: UIView
        
        switch textField {
        case providerField:
            containerView = providerContainerView
        case subscriberField:
            containerView = subscriberContainerView
        case nicknameField:
            containerView = nicknameContainerView
        default:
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
        case providerField:
            containerView = providerContainerView
        case subscriberField:
            containerView = subscriberContainerView
        case nicknameField:
            containerView = nicknameContainerView
        default:
            return
        }
        
        UIView.animate(withDuration: 0.2) {
            containerView.layer.borderColor = UIColor.systemGray5.cgColor
            containerView.layer.borderWidth = 1
            containerView.backgroundColor = .systemGray6
        }
        
        // Auto-validate on field exit
        if textField == providerField || textField == subscriberField {
            validateForm()
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // For subscriber field, only allow numbers
        if textField == subscriberField {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            return allowedCharacters.isSuperset(of: characterSet)
        }
        
        return true
    }
}
