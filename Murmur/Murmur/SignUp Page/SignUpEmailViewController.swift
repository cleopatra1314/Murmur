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

    private let emailTextField = MessageTypeTextField.authStyle(placeholder: "Email")
    private let passwordTextField = MessageTypeTextField.authStyle(placeholder: "Password")
    
    let logoMessageTypingAnimationView = LottieAnimationView(name: "LogoMessageTyping")
    
//    private let logoMessageTypingAnimationView: UIImageView = {
//        let logoMessageTypingAnimationView = UIImageView()
//        logoMessageTypingAnimationView.image = UIImage(named: "BlueParrot.png")
//        logoMessageTypingAnimationView.contentMode = .scaleAspectFit
//        return logoMessageTypingAnimationView
//    }()
//    private let titleLabel: UILabel = {
//        let titleLabel = UILabel()
//        titleLabel.text = "Create a Murmur Wall Account"
//        titleLabel.font = UIFont(name: "PingFangTC-Medium", size: 20)
//        titleLabel.numberOfLines = 0
//        titleLabel.textAlignment = .center
//        titleLabel.textColor = .PrimaryMidDarkContrast
//        return titleLabel
//    }()
//    private let stack: UIStackView = {
//        let stack = UIStackView()
//        stack.axis = .horizontal
//        stack.spacing = 18
//        return stack
//    }()
//    private let ball1: UIView = {
//        let ball1 = UIView()
//        ball1.frame = CGRect(x: 0, y: 0, width: 8, height: 8)
//        ball1.layer.cornerRadius = 4
//        ball1.backgroundColor = .PrimaryMiddle
//        return ball1
//    }()
//    private let ball2: UIView = {
//        let ball2 = UIView()
//        ball2.frame = CGRect(x: 0, y: 0, width: 8, height: 8)
//        ball2.layer.cornerRadius = 4
//        ball2.layer.borderColor = UIColor.PrimaryMiddle?.cgColor
//        ball2.layer.borderWidth = 2
//        return ball2
//    }()
    private let emailLabel: UILabel = {
        let emailLabel = UILabel()
        emailLabel.text = "Email"
        emailLabel.textColor = .SecondarySaturate
        return emailLabel
    }()
//    private let emailTextField: MessageTypeTextField = {
//        let emailTextField = MessageTypeTextField()
//        emailTextField.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
//        emailTextField.textColor = .SecondaryDark
//        emailTextField.placeholder = "Email"
////        emailTextField.attributedPlaceholder = NSAttributedString(string: "請輸入 email", attributes: [
////            NSAttributedString.Key.font: UIFont(name: "Helvetica-Bold", size: 18.0),
////            NSAttributedString.Key.kern: 1.5,
//////            NSAttributedString.Key.foregroundColor: UIColor.green
////        ])
//        emailTextField.layer.cornerRadius = 12
//        emailTextField.backgroundColor = .GrayScale20?.withAlphaComponent(0.9)
//        emailTextField.layer.addShineShadow()
//        return emailTextField
//    }()
    private let passwordLabel: UILabel = {
        let passwordLabel = UILabel()
        passwordLabel.text = "Password"
        passwordLabel.textColor = .SecondarySaturate
        return passwordLabel
    }()
//    private let passwordTextField: MessageTypeTextField = {
//        let passwordTextField = MessageTypeTextField()
//        passwordTextField.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
//        passwordTextField.textColor = .SecondaryDark
//        passwordTextField.placeholder = "Must contain at least 6 characters"
//        passwordTextField.layer.cornerRadius = 12
//        passwordTextField.backgroundColor = .GrayScale20?.withAlphaComponent(0.9)
//        passwordTextField.layer.addShineShadow()
//        return passwordTextField
//    }()
//    private let EULALabel: UILabel = {
//        let EULALabel = UILabel()
//        EULALabel.textColor = .SecondaryMidDark
//        EULALabel.text = "By creating an account, you agree to the:"
//        return EULALabel
//    }()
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
    private lazy var nextButton: UIButton = {
        let nextButton = UIButton()
        nextButton.setTitle("Next", for: .normal)
        nextButton.setTitleColor(.GrayScale20, for: .normal)
        nextButton.titleLabel?.font = UIFont(name: "PingFangTC-Medium", size: 16)
        nextButton.backgroundColor = .SecondaryMiddle
        nextButton.layer.cornerRadius = 12
        nextButton.addTarget(self, action: #selector(nextButtonTouchUpInside), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextButtonTouchDown), for: .touchDown)
        return nextButton
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        view.addGestureRecognizer(tapGesture)
        
        layoutView()
        lottieLogoMessageTyping()
        setActionButton()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = false
    }
    
    func setActionButton() {
        actionButton.setTitle("Next", for: .normal)
        actionButton.setTitleColor(.GrayScale20, for: .normal)
        actionButton.titleLabel?.font = UIFont(name: "PingFangTC-Medium", size: 16)
        actionButton.backgroundColor = .SecondaryMiddle
        actionButton.layer.cornerRadius = 12
        actionButton.addTarget(self, action: #selector(nextButtonTouchUpInside), for: .touchUpInside)
        actionButton.addTarget(self, action: #selector(nextButtonTouchDown), for: .touchDown)
    }
        
    // swiftlint:disable function_body_length
    @objc func termsOfServiceButtonTouchUpInside() {
        
        let privacyPolicyText = Constants.Text.eulaContent
        
        let controller = UIAlertController(title: "Terms Of Service", message: privacyPolicyText, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .cancel) { _ in
        }
        controller.addAction(okAction)
//        let cancelAction = UIAlertAction(title: "取消", style: .cancel)
//        controller.addAction(cancelAction)
        present(controller, animated: true)
        
//        let presentVC = PopupViewController()
//        presentVC.modalPresentationStyle = UIModalPresentationStyle.overCurrentContext
////        presentVC.modalPresentationStyle = UIModalPresentationStyle.custom
//        presentVC.modalPresentationStyle = .custom
//        presentVC.modalTransitionStyle = .crossDissolve
//
//        self.present(presentVC, animated: true) { [self] in
            
//            self.blackView.backgroundColor = .black
//            blackView.alpha = 0
//            self.navigationController?.view.addSubview(blackView)
////            self.view.addSubview(self.blackView)
////            self.view.bringSubviewToFront(self.blackView)
//            UIViewPropertyAnimator.runningPropertyAnimator(withDuration: 0.05, delay: 0) {
//                self.blackView.alpha = 0.5
//            }
            
//        }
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
    
    @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        view.endEditing(true)
    }
    
    @objc func nextButtonTouchDown() {// 点击改变背景色
        nextButton.backgroundColor = UIColor.SecondarySaturate
    }
    
    @objc func nextButtonTouchUpInside() {
        
        viewModel?.userEmail = emailTextField.text ?? ""
        viewModel?.userPassword = passwordTextField.text ?? ""
        coordinator?.showSignUpNickNamePage()
//        self.navigationController?.pushViewController(nickNameVC, animated: true)
        
    }
    
    private func setupSpecialLayout() {
       
        view.addSubview(emailTextField)
        view.addSubview(passwordTextField)
        
        emailTextField.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-20)
            make.leading.trailing.equalToSuperview().inset(30)
        }
        
        titleLabel.text = "Create a Murmur Wall Account"
    }
    
    private func layoutView() {
        
        self.view.backgroundColor = .PrimaryLighter
        
//        [logoMessageTypingAnimationView, titleLabel, stack, emailLabel, emailTextField, passwordLabel, passwordTextField, EULALabel, termsOfServiceButton, privacyPolicyButton, nextButton].forEach { subview in
//            self.view.addSubview(subview)
//        }
        [emailLabel, emailTextField, passwordLabel, passwordTextField].forEach { subview in
            self.view.addSubview(subview)
        }
        
//        [ball1, ball2].forEach { subview in
//            stack.addArrangedSubview(subview)
//        }
//        
//        ball1.snp.makeConstraints { make in
//            make.top.leading.bottom.equalTo(stack)
//            make.height.width.equalTo(8)
//        }
//        
//        ball2.snp.makeConstraints { make in
//            make.top.trailing.bottom.equalTo(stack)
//            make.height.width.equalTo(8)
//        }
        
//        logoMessageTypingAnimationView.snp.makeConstraints { make in
//            make.top.equalTo(self.view.safeAreaLayoutGuide).offset(22)
//            make.height.width.equalTo(34)
//            make.centerX.equalTo(self.view)
//        }
//        
//        titleLabel.snp.makeConstraints { make in
//            make.top.equalTo(logoMessageTypingAnimationView.snp.bottom).offset(4)
//            make.leading.greaterThanOrEqualTo(self.view).offset(60)
//            make.trailing.lessThanOrEqualTo(self.view).offset(-60)
//            make.centerX.equalTo(self.view)
//        }
//        stack.snp.makeConstraints { make in
//            make.top.equalTo(titleLabel.snp.bottom).offset(16)
//            make.centerX.equalTo(self.view)
//        }
        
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
//        EULALabel.snp.makeConstraints { make in
//            make.top.equalTo(passwordTextField.snp.bottom).offset(20)
//            make.leading.equalTo(passwordTextField)
//        }
//        termsOfServiceButton.snp.makeConstraints { make in
//            make.top.equalTo(EULALabel.snp.bottom).offset(0)
//            make.leading.equalTo(EULALabel)
//        }
//        privacyPolicyButton.snp.makeConstraints { make in
//            make.top.equalTo(EULALabel.snp.bottom).offset(0)
//            make.leading.equalTo(termsOfServiceButton.snp.trailing).offset(4)
//        }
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
            make.height.equalTo(39)
            make.width.equalTo(119)
            make.trailing.equalTo(self.view).offset(-30)
            make.top.equalTo(passwordTextField.snp.bottom).offset(112)
        }
        
    }
}
