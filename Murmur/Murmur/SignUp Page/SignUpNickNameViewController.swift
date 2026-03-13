//
//  SignUpNickNameViewController.swift
//  Murmur
//
//  Created by cleopatra on 2023/7/4.
//

import Foundation
import UIKit
import FirebaseAuth
import Lottie

class SignUpNickNameViewController: BaseAuthViewController {
    
    weak var coordinator: RegistrationCoordinator?
    var viewModel: SignUpViewModel?
    let logoMessageTypingAnimationView = LottieAnimationView(name: "LogoMessageTyping")

    private let nickNameLabel: UILabel = {
        let nickNameLabel = UILabel()
        nickNameLabel.text = "Nickname"
        nickNameLabel.textColor = .SecondarySaturate
        return nickNameLabel
    }()
    private let nickNameTextField = MessageTypeTextField.authStyle(placeholder: "Get a lovely name")
//    private let nickNameTextField: MessageTypeTextField = {
//        let nickNameTextField = MessageTypeTextField()
//        nickNameTextField.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
//        nickNameTextField.textColor = .SecondaryDark
//        nickNameTextField.placeholder = "Get a lovely name"
//        nickNameTextField.layer.cornerRadius = 12
//        nickNameTextField.backgroundColor = .GrayScale20?.withAlphaComponent(0.9)
//        nickNameTextField.layer.addShineShadow()
//        return nickNameTextField
//    }()
    private let profilePicLabel: UILabel = {
        let profilePicLabel = UILabel()
        profilePicLabel.text = "Profile photo"
        profilePicLabel.textColor = .SecondarySaturate
        return profilePicLabel
    }()
    private lazy var captureButton: UIButton = {
        let captureButton = UIButton(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        captureButton.setImage(UIImage(named: "Icons_Capture.png"), for: .normal)
        captureButton.tintColor = .GrayScale60
        captureButton.addTarget(self, action: #selector(captureButtonTouchUpInside), for: .touchUpInside)
        return captureButton
    }()
    private let captureLabel: UILabel = {
        let label = UILabel()
        label.text = "Tap the middle anchor point to set the photo~"
        label.textColor = UIColor.PrimaryMidDarkContrast
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    let profilePicView: UIView = {
        let profilePicView = UIView()
        profilePicView.backgroundColor = .PrimaryDefault?.withAlphaComponent(1)
        profilePicView.clipsToBounds = true
        return profilePicView
    }()
    lazy var profilePicImageView: UIImageView = {
        let profilePicImageView = UIImageView()
        profilePicImageView.image = UIImage(named: "userProfilePlaceholder.png")
        profilePicImageView.contentMode = .scaleAspectFill
        profilePicImageView.clipsToBounds = true
        return profilePicImageView
    }()
    private lazy var trashButton: UIButton = {
        let trashButton = UIButton(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        trashButton.setImage(UIImage(named: "Icons_Trash.png"), for: .normal)
        trashButton.addTarget(self, action: #selector(trashButtonTouchUpInside), for: .touchUpInside)
        trashButton.tintColor = .ErrorMidDark
        return trashButton
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        layoutView()
        lottieLogoMessageTyping()
        setUpActionButton()
        setupBinding()
        trashButton.isHidden = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.navigationBar.isHidden = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 在這裡設定圓角，因為此時 frame 已經根據 SnapKit 計算完成了
        let imageViewRadius = profilePicImageView.frame.width / 2
        profilePicImageView.layer.cornerRadius = imageViewRadius
        profilePicImageView.layer.borderColor = UIColor.lightGray.cgColor
        profilePicImageView.layer.borderWidth = 3
        
        let viewRadius = profilePicView.frame.width / 2
        profilePicView.layer.cornerRadius = viewRadius
        profilePicView.layer.borderColor = UIColor.GrayScale60?.cgColor
        profilePicView.layer.borderWidth = 3
    }
 
    private func setUpActionButton() {
        actionButton.setTitle("Sign Up", for: .normal)
        actionButton.setTitleColor(.GrayScale20, for: .normal)
        actionButton.titleLabel?.font = UIFont(name: "PingFangTC-Medium", size: 16)
        actionButton.backgroundColor = .SecondaryMiddle
        actionButton.layer.cornerRadius = 12
        actionButton.addTarget(self, action: #selector(signUpWithNickNameButtonTouchUpInside), for: .touchUpInside)
    }
    
    func lottieLogoMessageTyping() {
        logoMessageTypingAnimationView.play()
        logoMessageTypingAnimationView.loopMode = .loop
    }
    
    @objc func captureButtonTouchUpInside() {
        
        // 建立一個 UIImagePickerController 的實體
        let imagePickerController = UIImagePickerController()

        // 委任代理
        imagePickerController.delegate = self

        // 建立一個 UIAlertController 的實體
        // 設定 UIAlertController 的標題與樣式為 動作清單 (actionSheet)
        let imagePickerAlertController = UIAlertController(title: "Upload Image", message: "Select an Image", preferredStyle: .actionSheet)

        // 建立三個 UIAlertAction 的實體
        // 新增 UIAlertAction 在 UIAlertController actionSheet 的 動作 (action) 與標題
        let imageFromLibAction = UIAlertAction(title: "Album", style: .default) { (void) in

            // 判斷是否可以從照片圖庫取得照片來源
            if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {

                // 如果可以，指定 UIImagePickerController 的照片來源為 照片圖庫 (.photoLibrary)，並 present UIImagePickerController
                imagePickerController.sourceType = .photoLibrary
                self.present(imagePickerController, animated: true, completion: nil)
            }
        }
        let imageFromCameraAction = UIAlertAction(title: "Camera", style: .default) { (void) in

            // 判斷是否可以從相機取得照片來源
            if UIImagePickerController.isSourceTypeAvailable(.camera) {

                // 如果可以，指定 UIImagePickerController 的照片來源為 照片圖庫 (.camera)，並 present UIImagePickerController
                imagePickerController.sourceType = .camera
                self.present(imagePickerController, animated: true, completion: nil)
            }
        }

        // 新增一個取消動作，讓使用者可以跳出 UIAlertController
        let cancelAction = UIAlertAction(title: "Canecl", style: .cancel) { (void) in

            imagePickerAlertController.dismiss(animated: true, completion: nil)
        }

        // 將上面三個 UIAlertAction 動作加入 UIAlertController
        imagePickerAlertController.addAction(imageFromLibAction)
        imagePickerAlertController.addAction(imageFromCameraAction)
        imagePickerAlertController.addAction(cancelAction)

        // 當使用者按下 uploadBtnAction 時會 present 剛剛建立好的三個 UIAlertAction 動作與
        present(imagePickerAlertController, animated: true, completion: nil)
        
    }
    
    @objc func trashButtonTouchUpInside() {
        profilePicView.isHidden = false
        profilePicImageView.isHidden = true
        captureButton.isHidden = false
        captureButton.isEnabled = true
    }
    
    // MARK: Sign up，建立帳號成功後使用者將是已登入狀態，下次重新啟動 App 也會是已登入狀態
    @objc func signUpWithNickNameButtonTouchUpInside() {
        actionButton.backgroundColor = UIColor.SecondarySaturate
//        guard let userEmail else {
//            
//            print("userEmail is nil.")
//            return
//        }
//        guard let userPassword else {
//            print("userPassword is nil.")
//            return
//        }
//        guard let email = viewModel?.userEmail else {
//            print("Email has not been set.")
//            return
//        }
//        
//        guard let password = viewModel?.userPassword else {
//            print("Password has not been set.")
//            return
//        }
//        
//        guard let nickName = nickNameTextField.text else {
//            print("nickName is nil.")
//            return
//        }
//
//        guard let imageToUpload = profilePicImageView.image else {
//            let alert = UIAlertController(title: "提示", message: "尚未選擇照片，請先拍照或選取照片再發布。", preferredStyle: .alert)
//            alert.addAction(UIAlertAction(title: "確定", style: .default))
//            self.present(alert, animated: true)
//            return
//        }
        
        // 2. 將資料存入 ViewModel (這時 ViewModel 裡已經有上一頁傳來的 email/password 了)
        viewModel?.userNickName = nickNameTextField.text ?? ""
        viewModel?.profileImage = profilePicImageView.image
        
        // 3. 呼叫 ViewModel 執行註冊「三部曲」
        viewModel?.performSignUp()
    }
    			
    private func setupBinding() {
        viewModel?.onSuccess = { [weak self] in
            self?.coordinator?.finishFlow()
        }
        viewModel?.onError = { [weak self] msg in
            self?.view.makeToast(msg)
        }
        viewModel?.onLoadingStatusChanged = { [weak self] isLoading in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.actionButton.isEnabled = !isLoading
                self.actionButton.alpha = isLoading ? 0.5 : 1.0
                let title = isLoading ? "Signing Up..." : "Sign Up"
                self.actionButton.setTitle(title, for: .normal)
            }
        }
    }
    
    private func updateBallProgress() {
        ball1.backgroundColor = .PrimaryMiddle
        ball2.backgroundColor = .PrimaryMiddle // 第二步球變色
    }
    
    func layoutView() {
        
        self.view.backgroundColor = .PrimaryLighter
        
                [stack, nickNameLabel, nickNameTextField, profilePicLabel, profilePicView, profilePicImageView, captureButton, captureLabel, trashButton].forEach { subview in
                    self.view.addSubview(subview)
                }

        nickNameLabel.snp.makeConstraints { make in
            make.bottom.equalTo(nickNameTextField.snp.top).offset(-5)
            make.leading.equalTo(self.view).offset(30)
        }
        nickNameTextField.snp.makeConstraints { make in
            make.bottom.equalTo(profilePicLabel.snp.top).offset(-18)
            make.leading.equalTo(self.view).offset(30)
            make.trailing.equalTo(self.view).offset(-30)
            make.height.equalTo(43)
        }
        profilePicLabel.snp.makeConstraints { make in
            make.bottom.equalTo(profilePicView.snp.top).offset(-10)
            make.leading.equalTo(nickNameTextField)
        }
        profilePicView.snp.makeConstraints { make in
            make.top.equalTo(self.view.snp.centerY).offset(-30)
            make.centerX.equalTo(self.view)
            make.height.width.equalTo(184)
        }
        captureButton.snp.makeConstraints { make in
            make.center.equalTo(profilePicView)
            make.height.width.equalTo(72)
        }
        profilePicImageView.snp.makeConstraints { make in
            make.top.equalTo(self.view.snp.centerY).offset(-30)
            make.centerX.equalTo(self.view)
            make.height.width.equalTo(184)
        }
        captureLabel.snp.makeConstraints { make in
            make.centerX.equalTo(profilePicView)
            make.top.equalTo(profilePicImageView.snp.bottom).offset(16)
            make.trailing.equalTo(self.view).offset(-36)
            make.leading.equalTo(self.view).offset(36)
        }
        trashButton.snp.makeConstraints { make in
            make.bottom.equalTo(profilePicView).offset(-6)
            make.leading.equalTo(profilePicView.snp.trailing)
            make.height.width.equalTo(28)
        }
        actionButton.snp.makeConstraints { make in
            make.centerX.equalTo(view)
            make.bottom.equalTo(view).offset(-120)
        }
    }

}

extension SignUpNickNameViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // [String : Any]
        
        var selectedImageFromPicker: UIImage?
        
        // 取得從 UIImagePickerController 選擇的檔案
//        if let pickedImage = info[UIImagePickerControllerOriginalImage] as? UIImage {
//
//            selectedImageFromPicker = pickedImage
//        }
        
        // 可以自動產生一組獨一無二的 ID 號碼，方便等一下上傳圖片的命名
        let uniqueString = NSUUID().uuidString
        
        // 當判斷有 selectedImage 時，我們會在 if 判斷式裡將圖片上傳
//        if let selectedImage = selectedImageFromPicker {
//
//            print("\(uniqueString), \(selectedImage)")
//        }
        
        if let selectedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            // 在此處理選取的照片
            profilePicImageView.image = selectedImage
            viewModel?.profileImage = selectedImage
            
            profilePicImageView.isHidden = false
            profilePicView.isHidden = true
            captureButton.isHidden = true
            captureButton.isEnabled = false
            trashButton.isHidden = false
            
        }
        
        dismiss(animated: true, completion: nil)
    }
}
