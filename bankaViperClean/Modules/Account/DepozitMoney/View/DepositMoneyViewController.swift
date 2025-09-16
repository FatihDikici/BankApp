//
//  DepositMoneyViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 10.09.2025.
//

import UIKit

class DepositMoneyViewController: UIViewController {

    var presenter: DepositMoneyPresenterProtocol?

    // Modern UI Elements
    private let backgroundView = UIView()
    private let mainContainerView = UIView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let amountContainerView = UIView()
    private let currencyLabel = UILabel()
    
    private let amountTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "0.00"
        textField.keyboardType = .decimalPad
        textField.font = .systemFont(ofSize: 24, weight: .semibold)
        textField.textAlignment = .center
        textField.textColor = .white
        textField.backgroundColor = .clear
        textField.tintColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        textField.translatesAutoresizingMaskIntoConstraints = false
        
        // Placeholder styling
        textField.attributedPlaceholder = NSAttributedString(
            string: "0.00",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor(white: 1.0, alpha: 0.5)]
        )
        
        return textField
    }()

    private let depositButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("💰 Para Yatır", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        button.layer.cornerRadius = 25
        button.layer.shadowColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 0.8).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 12
        button.layer.shadowOpacity = 0.4
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapDepositButton), for: .touchUpInside)
        return button
    }()
    
    private let quickAmountStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .white
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // Quick amount buttons
    private let quickAmounts = ["100", "500", "1000", "2500"]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAnimations()
        presenter?.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateEntrance()
        
        // Gradient'i doğru boyutta ayarlama
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.updateGradientFrame()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateGradientFrame()
    }

    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.05, green: 0.1, blue: 0.05, alpha: 1.0)
        
        // Banking gradient background
        setupGradientBackground()
        
        // Navigation bar styling
        setupNavigationBar()
        
        // Main container setup
        setupMainContainer()
        
        // Setup quick amount buttons
        setupQuickAmountButtons()
        
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        let contentStackView = UIStackView(arrangedSubviews: [
            mainContainerView
        ])
        contentStackView.axis = .vertical
        contentStackView.spacing = 30
        contentStackView.alignment = .fill
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStackView)
        
        view.addSubview(activityIndicator)
        
        // Constraints
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content Stack
            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 40),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -40),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40),
            
            // Activity indicator
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Main container height
            mainContainerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 500)
        ])
    }
    
    func setupGradientBackground() {
        view.addSubview(backgroundView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor(red: 0.1, green: 0.6, blue: 0.3, alpha: 1.0).cgColor,  // Yeşil
            UIColor(red: 0.0, green: 0.4, blue: 0.8, alpha: 1.0).cgColor,  // Mavi
            UIColor(red: 0.05, green: 0.2, blue: 0.4, alpha: 1.0).cgColor  // Koyu mavi
        ]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        gradientLayer.locations = [0.0, 0.5, 1.0]
        backgroundView.layer.insertSublayer(gradientLayer, at: 0)
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    func setupNavigationBar() {
        title = ""
        
        // Navigation bar'ı şeffaf yap
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        
        // Back button'ı özelleştir
        let backButton = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(backButtonTapped))
        navigationItem.leftBarButtonItem = backButton
    }
    
    @objc private func backButtonTapped() {
        // Çıkış animasyonu ile geri dön
        UIView.animate(withDuration: 0.3, animations: {
            self.view.alpha = 0.8
            self.view.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func setupMainContainer() {
        mainContainerView.translatesAutoresizingMaskIntoConstraints = false
        mainContainerView.backgroundColor = UIColor(white: 1.0, alpha: 0.1)
        mainContainerView.layer.cornerRadius = 25
        mainContainerView.layer.borderWidth = 1
        mainContainerView.layer.borderColor = UIColor(white: 1.0, alpha: 0.2).cgColor
        
        // Glassmorphism effect
        mainContainerView.layer.shadowColor = UIColor.black.cgColor
        mainContainerView.layer.shadowOffset = CGSize(width: 0, height: 8)
        mainContainerView.layer.shadowRadius = 25
        mainContainerView.layer.shadowOpacity = 0.3
        
        // Title setup
        titleLabel.text = "💳 Para Yatırma"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Subtitle setup
        subtitleLabel.text = "Hesabınıza yatırmak istediğiniz miktarı girin"
        subtitleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textColor = UIColor(white: 0.9, alpha: 1.0)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Amount container setup
        setupAmountContainer()
        
        let mainStack = UIStackView(arrangedSubviews: [
            titleLabel,
            subtitleLabel,
            amountContainerView,
            quickAmountStackView,
            depositButton
        ])
        mainStack.axis = .vertical
        mainStack.spacing = 30
        mainStack.alignment = .fill
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        mainContainerView.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            // Button height
            depositButton.heightAnchor.constraint(equalToConstant: 55),
            
            // Main stack constraints
            mainStack.topAnchor.constraint(equalTo: mainContainerView.topAnchor, constant: 30),
            mainStack.leadingAnchor.constraint(equalTo: mainContainerView.leadingAnchor, constant: 25),
            mainStack.trailingAnchor.constraint(equalTo: mainContainerView.trailingAnchor, constant: -25),
            mainStack.bottomAnchor.constraint(equalTo: mainContainerView.bottomAnchor, constant: -30)
        ])
    }
    
    func setupAmountContainer() {
        amountContainerView.translatesAutoresizingMaskIntoConstraints = false
        amountContainerView.backgroundColor = UIColor(white: 1.0, alpha: 0.1)
        amountContainerView.layer.cornerRadius = 20
        amountContainerView.layer.borderWidth = 2
        amountContainerView.layer.borderColor = UIColor(white: 1.0, alpha: 0.3).cgColor
        
        // Glow effect
        amountContainerView.layer.shadowColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 0.5).cgColor
        amountContainerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        amountContainerView.layer.shadowRadius = 8
        amountContainerView.layer.shadowOpacity = 0.3
        
        // Currency label
        currencyLabel.text = "₺"
        currencyLabel.font = .systemFont(ofSize: 32, weight: .bold)
        currencyLabel.textColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        currencyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let amountStack = UIStackView(arrangedSubviews: [currencyLabel, amountTextField])
        amountStack.axis = .horizontal
        amountStack.spacing = 8
        amountStack.alignment = .center
        amountStack.translatesAutoresizingMaskIntoConstraints = false
        
        amountContainerView.addSubview(amountStack)
        
        NSLayoutConstraint.activate([
            amountContainerView.heightAnchor.constraint(equalToConstant: 80),
            
            amountStack.centerXAnchor.constraint(equalTo: amountContainerView.centerXAnchor),
            amountStack.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            amountStack.leadingAnchor.constraint(greaterThanOrEqualTo: amountContainerView.leadingAnchor, constant: 20),
            amountStack.trailingAnchor.constraint(lessThanOrEqualTo: amountContainerView.trailingAnchor, constant: -20)
        ])
    }
    
    func setupQuickAmountButtons() {
        quickAmountStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for amount in quickAmounts {
            let button = UIButton(type: .system)
            button.setTitle("₺\(amount)", for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            button.setTitleColor(.white, for: .normal)
            button.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
            button.layer.cornerRadius = 18
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(white: 1.0, alpha: 0.3).cgColor
            button.translatesAutoresizingMaskIntoConstraints = false
            
            // Button animasyonları
            button.addTarget(self, action: #selector(quickAmountButtonTouchDown(_:)), for: .touchDown)
            button.addTarget(self, action: #selector(quickAmountButtonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
            button.addTarget(self, action: #selector(quickAmountButtonTapped(_:)), for: .touchUpInside)
            
            button.heightAnchor.constraint(equalToConstant: 36).isActive = true
            
            quickAmountStackView.addArrangedSubview(button)
        }
    }
    
    func setupAnimations() {
        // Initial animation state
        mainContainerView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        mainContainerView.alpha = 0
    }
    
    func animateEntrance() {
        // Main container animation
        UIView.animate(withDuration: 0.8, delay: 0.1, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
            self.mainContainerView.alpha = 1
            self.mainContainerView.transform = .identity
        }
        
        // Quick amount buttons staggered animation
        for (index, button) in quickAmountStackView.arrangedSubviews.enumerated() {
            button.alpha = 0
            button.transform = CGAffineTransform(translationX: 0, y: 20)
            
            UIView.animate(withDuration: 0.5, delay: 0.5 + Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3) {
                button.alpha = 1
                button.transform = .identity
            }
        }
    }
    
    func updateGradientFrame() {
        if let gradientLayer = backgroundView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
    }
    
    // MARK: - Button Actions
    @objc func quickAmountButtonTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            sender.backgroundColor = UIColor(white: 1.0, alpha: 0.25)
        }
    }
    
    @objc func quickAmountButtonTouchUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
            sender.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        }
    }
    
    @objc func quickAmountButtonTapped(_ sender: UIButton) {
        guard let title = sender.titleLabel?.text else { return }
        let amount = title.replacingOccurrences(of: "₺", with: "")
        self.amountTextField.text = amount

        // Highlight animation
        UIView.animate(withDuration: 0.2, animations: {
            sender.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 0.3)
            self.amountTextField.text = amount
            
            // Amount container glow effect
            self.amountContainerView.layer.shadowOpacity = 0.6
            self.amountContainerView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                sender.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
                self.amountContainerView.layer.shadowOpacity = 0.3
                self.amountContainerView.transform = .identity
            }
        }
    }
    
    @objc func depositButtonTouchDown() {
        UIView.animate(withDuration: 0.1) {
            self.depositButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.depositButton.backgroundColor = UIColor(red: 0.2, green: 0.8, blue: 0.5, alpha: 1.0)
        }
    }
    
    @objc func depositButtonTouchUp() {
        UIView.animate(withDuration: 0.1) {
            self.depositButton.transform = .identity
            self.depositButton.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        }
    }

    @objc private func didTapDepositButton() {
        // Button press animasyonları
        depositButton.addTarget(self, action: #selector(depositButtonTouchDown), for: .touchDown)
        depositButton.addTarget(self, action: #selector(depositButtonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        // Success animation
        UIView.animate(withDuration: 0.2, animations: {
            self.depositButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.depositButton.transform = .identity
            }
        }
        
        presenter?.didTapDepositButton(amount: amountTextField.text)
    }
}

extension DepositMoneyViewController: DepositMoneyViewProtocol {
    func showLoading() {
        UIView.animate(withDuration: 0.3) {
            self.activityIndicator.startAnimating()
            self.depositButton.isEnabled = false
            self.mainContainerView.alpha = 0.6
            self.depositButton.backgroundColor = UIColor(white: 0.5, alpha: 0.5)
        }
    }

    func hideLoading() {
        UIView.animate(withDuration: 0.3) {
            self.activityIndicator.stopAnimating()
            self.depositButton.isEnabled = true
            self.mainContainerView.alpha = 1.0
            self.depositButton.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        }
    }

    func showSuccess(message: String) {
        // Success animation
        UIView.animate(withDuration: 0.4, animations: {
            self.mainContainerView.backgroundColor = UIColor(red: 0.2, green: 0.8, blue: 0.2, alpha: 0.3)
            self.mainContainerView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
        }) { _ in
            UIView.animate(withDuration: 0.4) {
                self.mainContainerView.backgroundColor = UIColor(white: 1.0, alpha: 0.1)
                self.mainContainerView.transform = .identity
            }
        }
        
        let alert = UIAlertController(title: "✅ Başarılı", message: message, preferredStyle: .alert)
        alert.view.tintColor = UIColor(red: 0.3, green: 0.9, blue: 0.6, alpha: 1.0)
        
        alert.addAction(UIAlertAction(title: "Tamam", style: .default, handler: { _ in
            self.presenter?.router?.navigateBackToHome(from: self)
        }))
        present(alert, animated: true, completion: nil)
    }

    func showError(message: String) {
        // Error animation
        UIView.animate(withDuration: 0.1, animations: {
            self.mainContainerView.transform = CGAffineTransform(translationX: -10, y: 0)
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                self.mainContainerView.transform = CGAffineTransform(translationX: 10, y: 0)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    self.mainContainerView.transform = .identity
                }
            }
        }
        
        let alert = UIAlertController(title: "❌ Hata", message: message, preferredStyle: .alert)
        alert.view.tintColor = UIColor.systemRed
        
        alert.addAction(UIAlertAction(title: "Tamam", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}
