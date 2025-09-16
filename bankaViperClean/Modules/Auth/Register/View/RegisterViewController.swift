//
//  RegisterViewController.swift
//  bankaVIPER
//
//  Created by MB-BTMC001 on 2.09.2025.
//

import UIKit

class RegisterViewController: UIViewController,RegisterViewProtocol {
    
    var presenter: RegisterPresenterProtocol?
    
            let nameField: UITextField = {
            let tf = UITextField()
            tf.placeholder = "Ad Soyad"
            tf.autocapitalizationType = .none
            tf.borderStyle = .roundedRect
             
            return tf
        }()

            let emailField: UITextField = {
            let tf = UITextField()
            tf.placeholder = "E-posta"
            tf.autocapitalizationType = .none
            tf.keyboardType = .emailAddress
            tf.borderStyle = .roundedRect
            return tf
        }()

            let passwordField: UITextField = {
            let tf = UITextField()
            tf.placeholder = "Şifre (min 6)"
            tf.isSecureTextEntry = true
            tf.borderStyle = .roundedRect
            return tf
        }()

            let repasswordField: UITextField = {
            let tf = UITextField()
            tf.placeholder = "Şifre (tekrar)"
            tf.isSecureTextEntry = true
            tf.borderStyle = .roundedRect
            return tf
        }()
    
  

            let registerButton: UIButton = {
            let b = UIButton(type: .system)
            b.setTitle("Hesap Oluştur", for: .normal)
            b.addTarget(nil, action: #selector(onRegister), for: .touchUpInside)
            return b
        }()

            let spinner = UIActivityIndicatorView(style: .medium)

        override func viewDidLoad() {
            super.viewDidLoad()
            title = "Kayıt Ol"
            view.backgroundColor = .systemBackground
            registerButton.addTarget(self, action: #selector(onRegister), for: .touchUpInside)
            layout()
        }

        private func layout() {
            [nameField, emailField, passwordField, repasswordField, registerButton, spinner].forEach {
                $0.translatesAutoresizingMaskIntoConstraints = false
                view.addSubview($0)
            }

            NSLayoutConstraint.activate([
                nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
                nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

                emailField.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 12),
                emailField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
                emailField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),

                passwordField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 12),
                passwordField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
                passwordField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),

                repasswordField.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 12),
                repasswordField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
                repasswordField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),

                registerButton.topAnchor.constraint(equalTo: repasswordField.bottomAnchor, constant: 20),
                registerButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

                spinner.topAnchor.constraint(equalTo: registerButton.bottomAnchor, constant: 20),
                spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor)
            ])
        }

        @objc func onRegister() {
            presenter?.didTappedRegister(
                name: nameField.text ?? "",
                email: emailField.text ?? "",
                password: passwordField.text ?? "",
                repassword: repasswordField.text ?? ""
            )
        }

        func showLoading(_ show: Bool) {
            show ? spinner.startAnimating() : spinner.stopAnimating()
            view.isUserInteractionEnabled = !show
        }

        func showError(_ message: String) {
            let ac = UIAlertController(title: "Hata", message: message, preferredStyle: .alert)
            ac.addAction(UIAlertAction(title: "Tamam", style: .default))
            present(ac, animated: true)
        }
    }


