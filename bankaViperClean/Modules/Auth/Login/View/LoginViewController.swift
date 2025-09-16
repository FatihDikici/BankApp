//
//  LoginViewController.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import UIKit

final class LoginViewController: UIViewController, LoginViewProtocol {
    
    var presenter: LoginPresenterProtocol!
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let contentView = UIView()
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "building.2.crop.circle.fill")
        imageView.tintColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "BankVK"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Güvenli ve hızlı bankacılık deneyimi"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()
    
    private let emailContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let emailIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "envelope.fill")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let emailField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "E-posta adresinizi giriniz"
        tf.autocapitalizationType = .none
        tf.keyboardType = .emailAddress
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.borderStyle = .none
        return tf
    }()
    
    private let passwordContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        return view
    }()
    
    private let passwordIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "lock.fill")
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Şifrenizi giriniz"
        tf.isSecureTextEntry = true
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.borderStyle = .none
        return tf
    }()
    
    private let passwordToggleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "eye"), for: .normal)
        button.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        button.tintColor = .systemGray
        return button
    }()
    
    private let forgotPasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Şifremi Unuttum", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0), for: .normal)
        return button
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Giriş Yap", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray4
        return view
    }()
    
    private let orLabel: UILabel = {
        let label = UILabel()
        label.text = "veya"
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.backgroundColor = .systemBackground
        label.textAlignment = .center
        return label
    }()
    
    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Hesap Oluştur", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.setTitleColor(UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0), for: .normal)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 2
        button.layer.borderColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor
        return button
    }()
    
    private let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
        setupKeyboardObservers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = UIColor.systemGroupedBackground
        
        // Add gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.systemBackground.cgColor,
            UIColor.systemGroupedBackground.cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        setupLayout()
        setupActions()
        setupFieldDelegates()
    }
    
    private func setupLayout() {
        // Add all subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [logoImageView, titleLabel, subtitleLabel, emailContainerView,
         passwordContainerView, forgotPasswordButton, loginButton,
         dividerView, orLabel, registerButton, spinner].forEach {
            contentView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
     
        emailContainerView.addSubview(emailIconImageView)
        emailContainerView.addSubview(emailField)
        
       
        passwordContainerView.addSubview(passwordIconImageView)
        passwordContainerView.addSubview(passwordField)
        passwordContainerView.addSubview(passwordToggleButton)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        emailIconImageView.translatesAutoresizingMaskIntoConstraints = false
        emailField.translatesAutoresizingMaskIntoConstraints = false
        passwordIconImageView.translatesAutoresizingMaskIntoConstraints = false
        passwordField.translatesAutoresizingMaskIntoConstraints = false
        passwordToggleButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
         
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
         
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
        
            logoImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 60),
            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 80),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),
            
         
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            
            emailContainerView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
            emailContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            emailContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            emailContainerView.heightAnchor.constraint(equalToConstant: 56),
            
          
            emailIconImageView.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor, constant: 16),
            emailIconImageView.centerYAnchor.constraint(equalTo: emailContainerView.centerYAnchor),
            emailIconImageView.widthAnchor.constraint(equalToConstant: 20),
            emailIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
           
            emailField.leadingAnchor.constraint(equalTo: emailIconImageView.trailingAnchor, constant: 12),
            emailField.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor, constant: -16),
            emailField.centerYAnchor.constraint(equalTo: emailContainerView.centerYAnchor),
            
          
            passwordContainerView.topAnchor.constraint(equalTo: emailContainerView.bottomAnchor, constant: 16),
            passwordContainerView.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor),
            passwordContainerView.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor),
            passwordContainerView.heightAnchor.constraint(equalToConstant: 56),
            
           
            passwordIconImageView.leadingAnchor.constraint(equalTo: passwordContainerView.leadingAnchor, constant: 16),
            passwordIconImageView.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            passwordIconImageView.widthAnchor.constraint(equalToConstant: 20),
            passwordIconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            
            passwordField.leadingAnchor.constraint(equalTo: passwordIconImageView.trailingAnchor, constant: 12),
            passwordField.trailingAnchor.constraint(equalTo: passwordToggleButton.leadingAnchor, constant: -8),
            passwordField.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            
            
            passwordToggleButton.trailingAnchor.constraint(equalTo: passwordContainerView.trailingAnchor, constant: -16),
            passwordToggleButton.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            passwordToggleButton.widthAnchor.constraint(equalToConstant: 24),
            passwordToggleButton.heightAnchor.constraint(equalToConstant: 24),
            
          
            forgotPasswordButton.topAnchor.constraint(equalTo: passwordContainerView.bottomAnchor, constant: 12),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: passwordContainerView.trailingAnchor),
            
            
            loginButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 24),
            loginButton.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor),
            loginButton.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor),
            loginButton.heightAnchor.constraint(equalToConstant: 52),
            
           
            dividerView.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 32),
            dividerView.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor),
            dividerView.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor),
            dividerView.heightAnchor.constraint(equalToConstant: 1),
            
           
            orLabel.centerYAnchor.constraint(equalTo: dividerView.centerYAnchor),
            orLabel.centerXAnchor.constraint(equalTo: dividerView.centerXAnchor),
            orLabel.widthAnchor.constraint(equalToConstant: 60),
            
            
            registerButton.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 24),
            registerButton.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor),
            registerButton.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor),
            registerButton.heightAnchor.constraint(equalToConstant: 52),
            
            
            spinner.topAnchor.constraint(equalTo: registerButton.bottomAnchor, constant: 32),
            spinner.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            spinner.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    private func setupActions() {
        loginButton.addTarget(self, action: #selector(onLogin), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(onGoRegister), for: .touchUpInside)
        passwordToggleButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(onForgotPassword), for: .touchUpInside)
        
        // Add touch gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupFieldDelegates() {
        emailField.delegate = self
        passwordField.delegate = self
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
    
    
    @objc private func onLogin() {
        presenter.didTapLogin(email: emailField.text ?? "", password: passwordField.text ?? "")
    }
    
    @objc private func onGoRegister() {
        presenter.didTapGoRegister()
    }
    
    @objc private func togglePasswordVisibility() {
        passwordToggleButton.isSelected.toggle()
        passwordField.isSecureTextEntry = !passwordToggleButton.isSelected
    }
    
    @objc private func onForgotPassword() {
        // Handle forgot password action
        let alert = UIAlertController(title: "Şifremi Unuttum",message: "E-posta adresinizi girin, size şifre sıfırlama linki gönderelim.",preferredStyle: .alert)

        alert.addTextField { textField in
            textField.placeholder = "E-posta"
            textField.keyboardType = .emailAddress
        }
        
        let sendAction = UIAlertAction(title: "Gönder", style: .default) { _ in
            // Handle password reset
        }
        let cancelAction = UIAlertAction(title: "İptal", style: .cancel)
        
        alert.addAction(sendAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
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
    
    func showLoading(_ show: Bool) {
        DispatchQueue.main.async { [weak self] in
            if show {
                self?.spinner.startAnimating()
                self?.loginButton.isEnabled = false
                self?.loginButton.alpha = 0.6
            } else {
                self?.spinner.stopAnimating()
                self?.loginButton.isEnabled = true
                self?.loginButton.alpha = 1.0
            }
            self?.view.isUserInteractionEnabled = !show
        }
    }
    
    func showError(_ message: String) {
        let alert = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Tamam", style: .default))
        present(alert, animated: true)
    }
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}


extension LoginViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == emailField {
            passwordField.becomeFirstResponder()
        } else if textField == passwordField {
            textField.resignFirstResponder()
            onLogin()
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == emailField {
            emailContainerView.layer.borderColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor
            emailContainerView.layer.borderWidth = 2
        } else if textField == passwordField {
            passwordContainerView.layer.borderColor = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor
            passwordContainerView.layer.borderWidth = 2
        }
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == emailField {
            emailContainerView.layer.borderColor = UIColor.systemGray5.cgColor
            emailContainerView.layer.borderWidth = 1
        } else if textField == passwordField {
            passwordContainerView.layer.borderColor = UIColor.systemGray5.cgColor
            passwordContainerView.layer.borderWidth = 1
        }
    }
}
