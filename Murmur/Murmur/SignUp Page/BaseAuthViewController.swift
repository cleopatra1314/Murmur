//
//  BaseAuthViewController.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/8.
//

import Foundation
import UIKit
import Lottie

class BaseAuthViewController: UIViewController {
    
    // MARK: - 共用 UI 元件
    let logoAnimationView = LottieAnimationView(name: "LogoMessageTyping")
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Create a Murmur Wall Account"
        label.font = UIFont(name: "PingFangTC-Medium", size: 20)
        label.textAlignment = .center
        label.textColor = .PrimaryMidDarkContrast
        return label
    }()
    
    let stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        return stack
    }()
    let ball1: UIView = {
        let ball1 = UIView()
        //        ball1.frame = CGRect(x: 0, y: 0, width: 8, height: 8)
        ball1.layer.cornerRadius = 4
        ball1.backgroundColor = .PrimaryMiddle
        return ball1
    }()
    let ball2: UIView = {
        let ball2 = UIView()
        //        ball2.frame = CGRect(x: 0, y: 0, width: 8, height: 8)
        ball2.layer.cornerRadius = 4
        ball2.backgroundColor = .PrimaryMiddle
        return ball2
    }()
    
    // 共用的下一步按鈕
    let actionButton: UIButton = {
        let btn = UIButton()
        btn.setTitleColor(.GrayScale20, for: .normal)
        btn.backgroundColor = .SecondaryMiddle
        btn.titleLabel?.font = UIFont(name: "PingFangTC-Medium", size: 16)
        btn.layer.cornerRadius = 12
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .PrimaryLighter
        setupBaseLayout()
        logoAnimationView.play()
        logoAnimationView.loopMode = .loop
        addTapGesture()
    }
    
    private func addTapGesture(){
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupBaseLayout() {
        // 將共用元件加入 view
        [logoAnimationView, titleLabel, stack, actionButton].forEach { view.addSubview($0) }
        [ball1, ball2].forEach { subview in
            stack.addArrangedSubview(subview)
        }
        
        ball1.snp.makeConstraints { make in
            make.height.width.equalTo(8)
        }
        ball2.snp.makeConstraints { make in
            make.height.width.equalTo(8)
        }
        
        // 這裡寫死 logo 和 title 的 SnapKit 位置，因為每個頁面都一樣
        logoAnimationView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(22)
            make.centerX.equalToSuperview()
            make.height.width.equalTo(34)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(logoAnimationView.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
        }
        
        stack.snp.makeConstraints { make in
                    make.top.equalTo(titleLabel.snp.bottom).offset(16)
                    make.centerX.equalTo(self.view)
                }
        
        // 設定按鈕的基本位置（之後各頁面可以微調）
        actionButton.snp.makeConstraints { make in
            make.height.equalTo(39)
            make.width.equalTo(119)
        }
    }
    
    @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        view.endEditing(true)
    }
    
}
