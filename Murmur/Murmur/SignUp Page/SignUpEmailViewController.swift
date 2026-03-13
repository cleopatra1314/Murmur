//
//  SignUpEmailViewController.swift
//  Murmur
//
//  Created by cleopatra on 2023/7/4.
//

import Foundation
import UIKit
import FirebaseAuth
import Lottie
import SnapKit

class SignUpEmailViewController: BaseAuthViewController {
    
    weak var coordinator: RegistrationCoordinator?
    var viewModel: SignUpViewModel?

    private let emailTextField = MessageTypeTextField.authStyle(placeholder: "Enter email")
    private let passwordTextField = MessageTypeTextField.authStyle(placeholder: "Enter Password")
    
    let logoMessageTypingAnimationView = LottieAnimationView(name: "LogoMessageTyping")
    private let emailLabel: UILabel = {
        let emailLabel = UILabel()
        emailLabel.text = "Email"
        emailLabel.textColor = .SecondarySaturate
        return emailLabel
    }()
    private let passwordLabel: UILabel = {
        let passwordLabel = UILabel()
        passwordLabel.text = "Password"
        passwordLabel.textColor = .SecondarySaturate
        return passwordLabel
    }()
    private let EULALabel: UILabel = {
        let label = UILabel()
        label.textColor = .SecondaryMidDark
        label.text = "By signing up, you agree to the following agreements."
        label.numberOfLines = 0
        return label
    }()
    lazy var termsOfServiceButton: UIButton = {
        let termsOfServiceButton = UIButton()
        termsOfServiceButton.setTitle("Terms Of Service,", for: .normal)
        termsOfServiceButton.setTitleColor(UIColor.SecondarySaturate, for: .normal)
        termsOfServiceButton.addTarget(self, action: #selector(termsOfServiceButtonTouchUpInside), for: .touchUpInside)
        return termsOfServiceButton
    }()
    lazy var privacyPolicyButton: UIButton = {
        let privacyPolicyButton = UIButton()
        privacyPolicyButton.setTitle("Privacy Policy", for: .normal)
        privacyPolicyButton.setTitleColor(UIColor.SecondarySaturate, for: .normal)
        privacyPolicyButton.addTarget(self, action: #selector(privacyPolicyButtonTouchUpInside), for: .touchUpInside)
        return privacyPolicyButton
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        layoutView()
        lottieLogoMessageTyping()
        setActionButton()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = false
    }

    private func setActionButton() {
        actionButton.setTitle("Next", for: .normal)
        actionButton.addTarget(self, action: #selector(actionButtonTouchUpInside), for: .touchUpInside)
        actionButton.addTarget(self, action: #selector(actionButtonTouchDown), for: .touchDown)
    }
        
    @objc func termsOfServiceButtonTouchUpInside() {
        
        let controller = UIAlertController(title: "Terms Of Service", message: "\(Constants.Text.eulaTitle)\n\(Constants.Text.eulaContent)", preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .cancel) { _ in
        }
        controller.addAction(okAction)

        present(controller, animated: true)
    }
    
    @objc func privacyPolicyButtonTouchUpInside() {
        
        let pushVC = PrivacyPolicyViewController()
        self.navigationController?.pushViewController(pushVC, animated: true)
   
    }
    
    func lottieLogoMessageTyping() {
        logoMessageTypingAnimationView.play()
        logoMessageTypingAnimationView.loopMode = .loop
    }
    
    // 當點擊view任何一處鍵盤收起
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    @objc func actionButtonTouchDown() {// 点击改变背景色
        actionButton.backgroundColor = UIColor.SecondarySaturate
    }
    
    @objc func actionButtonTouchUpInside() {
        
        viewModel?.userEmail = emailTextField.text ?? ""
        viewModel?.userPassword = passwordTextField.text ?? ""
        coordinator?.showSignUpNickNamePage()
//        self.navigationController?.pushViewController(nickNameVC, animated: true)
        
    }
    
    private func layoutView() {
        
        self.view.backgroundColor = .PrimaryLighter
        ball1.backgroundColor = UIColor.SecondaryMiddle

        [emailLabel, emailTextField, passwordLabel, passwordTextField, EULALabel, termsOfServiceButton, privacyPolicyButton].forEach { subview in
            self.view.addSubview(subview)
        }
        
        passwordLabel.snp.makeConstraints { make in
            make.bottom.equalTo(passwordTextField.snp.top).offset(-5)
            make.leading.equalTo(self.view).offset(30)
        }
        passwordTextField.snp.makeConstraints { make in
            make.bottom.equalTo(self.view.snp.centerY).offset(8)
            make.leading.equalTo(self.view).offset(30)
            make.trailing.equalTo(self.view).offset(-30)
            make.height.equalTo(43)
        }
        EULALabel.snp.makeConstraints { make in
            make.top.equalTo(passwordTextField.snp.bottom).offset(20)
            make.leading.trailing.equalTo(passwordTextField)
        }
        termsOfServiceButton.snp.makeConstraints { make in
            make.top.equalTo(EULALabel.snp.bottom).offset(0)
            make.leading.equalTo(EULALabel)
        }
        privacyPolicyButton.snp.makeConstraints { make in
            make.top.equalTo(EULALabel.snp.bottom).offset(0)
            make.leading.equalTo(termsOfServiceButton.snp.trailing).offset(20)
        }
        emailTextField.snp.makeConstraints { make in
            make.bottom.equalTo(passwordLabel.snp.top).offset(-18)
            make.leading.equalTo(self.view).offset(30)
            make.trailing.equalTo(self.view).offset(-30)
            make.height.equalTo(43)
        }
        emailLabel.snp.makeConstraints { make in
            make.bottom.equalTo(emailTextField.snp.top).offset(-5)
            make.leading.equalTo(passwordTextField)
        }
        actionButton.snp.makeConstraints { make in
            make.trailing.equalTo(self.view).offset(-30)
            make.top.equalTo(passwordTextField.snp.bottom).offset(112)
        }
        
    }
}
