//
//  RegistrationCoordinator.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/8.
//

import UIKit

class RegistrationCoordinator {
    var navigationController: UINavigationController
    
    // 整個流程共用同一個 ViewModel (資料行李箱)
    private let viewModel = SignUpViewModel()
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        showSignIn() // 起點
    }
    
    func showSignIn() {
        let vc = SignInViewController()
        vc.coordinator = self
        vc.viewModel = self.viewModel
        
        navigationController.viewControllers = [vc]
    }
    
    func showSignUpEmail() {
        let vc = SignUpEmailViewController()
        vc.coordinator = self
        vc.viewModel = self.viewModel
        navigationController.pushViewController(vc, animated: true)
    }
    
    func showSignUpNickName() {
        let vc = SignUpNickNameViewController()
        vc.coordinator = self
        vc.viewModel = self.viewModel
        navigationController.pushViewController(vc, animated: true)
    }
    
    func finishFlow() {
        // 註冊或登入成功，切換 Root 至 TabBar
        if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
            let mainVC = CustomTabBarController()
            window.rootViewController = mainVC
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
        }
    }
}
