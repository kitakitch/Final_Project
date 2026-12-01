//
//  LoginViewController.swift
//  Final_Project
//
//  Created by uli on 1/12/2569 BE.
//

import UIKit

import UIKit

final class LoginViewController: UIViewController {

    @IBOutlet weak var identifierTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var rememberMeButton: UIButton!

    private var isRememberMeSelected = false

    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true

        if let savedId = UserSessionManager.shared.getRememberedIdentifier(), !savedId.isEmpty {
            identifierTextField.text = savedId
            isRememberMeSelected = true
            updateRememberMeAppearance()
        }
    }

    @IBAction func rememberMeTapped(_ sender: UIButton) {
        isRememberMeSelected.toggle()
        updateRememberMeAppearance()
    }

    private func updateRememberMeAppearance() {
        let iconName = isRememberMeSelected ? "checkmark.square.fill" : "square"
        rememberMeButton.setImage(UIImage(systemName: iconName), for: .normal)
    }

    @IBAction func loginTapped(_ sender: UIButton) {
        let identifier = identifierTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        let result = UserSessionManager.shared.login(
            identifier: identifier,
            password: password,
            rememberMe: isRememberMeSelected
        )

        switch result {
        case .success:
            navigateToMainApp()
        case .failure(let error):
            showAlert(title: "เข้าสู่ระบบไม่สำเร็จ", message: error.message)
        }
    }

    @IBAction func forgotPasswordTapped(_ sender: UIButton) {
        let trimmedId = (identifierTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let user = UserSessionManager.shared.getAllUsers().first(where: { $0.identifier.lowercased() == trimmedId }) {
            showAlert(title: "ข้อมูลรหัสผ่าน", message: "รหัสผ่านของ \(user.identifier) คือ: \(user.password)")
        } else {
            showAlert(title: "ลืมรหัสผ่าน", message: "กรุณากรอกอีเมลหรือชื่อผู้ใช้ให้ตรงกับบัญชีที่สมัครไว้ก่อนกดลืมรหัสผ่าน")
        }
    }

    @IBAction func goToSignupTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let signupVC = storyboard.instantiateViewController(withIdentifier: "SignupViewController")
        signupVC.modalPresentationStyle = .fullScreen
        present(signupVC, animated: true)
    }

    private func navigateToMainApp() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let mainVC = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")
        mainVC.modalPresentationStyle = .fullScreen

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = mainVC
            window.makeKeyAndVisible()
            UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve, animations: nil)
        } else {
            present(mainVC, animated: true)
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ตกลง", style: .default))
        present(alert, animated: true)
    }
}
