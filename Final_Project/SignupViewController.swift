//
//  SignupViewController.swift
//  Final_Project
//
//  Created by uli on 1/12/2569 BE.
//

import UIKit

final class SignupViewController: UIViewController {

    @IBOutlet weak var displayNameTextField: UITextField!
    @IBOutlet weak var identifierTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true
        confirmPasswordTextField.isSecureTextEntry = true
    }

    @IBAction func createAccountTapped(_ sender: UIButton) {
        let name = displayNameTextField.text ?? ""
        let identifier = identifierTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        let confirmPassword = confirmPasswordTextField.text ?? ""

        guard password == confirmPassword else {
            showAlert(title: "รหัสผ่านไม่ตรงกัน", message: "กรุณากรอกรหัสผ่านและยืนยันรหัสผ่านให้ตรงกัน")
            return
        }

        let result = UserSessionManager.shared.register(
            displayName: name,
            identifier: identifier,
            password: password
        )

        switch result {
        case .success(let user):
            showAlert(title: "สมัครสมาชิกสำเร็จ", message: "ยินดีต้อนรับ \(user.displayName) สามารถเข้าสู่ระบบได้เลย") { [weak self] in
                self?.dismiss(animated: true)
            }
        case .failure(let error):
            showAlert(title: "สมัครสมาชิกไม่สำเร็จ", message: error.message)
        }
    }

    @IBAction func goToLoginTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ตกลง", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}
