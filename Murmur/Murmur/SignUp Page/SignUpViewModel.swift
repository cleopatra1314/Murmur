//
//  SignUpViewModel.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/6.

import UIKit
import FirebaseAuth

class SignUpViewModel {
    
    // 整個流程共享的資料
    var userEmail = ""
    var userPassword = ""
    var userNickName = ""
    var profileImage: UIImage?
    
    // 專門給登入頁面使用的狀態回報
    var onLoginError: ((String) -> Void)?
    var onLoginSuccess: (() -> Void)?
//    var onLoadingStatusChanged: ((Bool) -> Void)?
    
    // 狀態回報
    var onLoadingStatusChanged: ((Bool) -> Void)?
    var onLoading: ((Bool) -> Void)?
    var onSuccess: (() -> Void)?
    var onError: ((String) -> Void)?
    
//    // 暫存來自上個頁面的資料
//    var userEmail: String?
//    var userPassword: String?
    
//    func signUp(nickName: String, image: UIImage) {
//        guard let email = userEmail, let password = userPassword else {
//            onError?("註冊資訊不完整")
//            return
//        }
//        
//        onLoadingStatusChanged?(true)
//        
//        // Step 1: 上傳頭像
//        FirebaseManager.shared.uploadImage(image) { [weak self] result in
//            switch result {
//            case .success(let url):
//                // Step 2: 創建 Auth 會員
//                self?.createAuthUser(email: email, password: password, nickName: nickName, imageUrl: url.absoluteString)
//            case .failure(let error):
//                self?.onLoadingStatusChanged?(false)
//                self?.onError?(error.localizedDescription)
//            }
//        }
//    }
    
//    private func createAuthUser(email: String, password: String, nickName: String, imageUrl: String) {
//        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
//            if let error = error {
//                self?.onLoadingStatusChanged?(false)
//                self?.onError?(error.localizedDescription)
//                return
//            }
//            
//            guard let uid = result?.user.uid else { return }
//            
//            // Step 3: 初始化 Firestore 使用者資料
//            let userProfile = Users(
//                onlineState: true,
//                userName: nickName,
//                userPortrait: imageUrl,
//                location: ["latitude": 0.0, "longitude": 0.0]
//            )
//            
//            self?.saveUserToFirestore(uid: uid, profile: userProfile)
//        }
//    }
    
//    private func saveUserToFirestore(uid: String, profile: Users) {
//        // 這裡可以使用之前學到的 setData(from: profile)
//        do {
//            try database.collection("userTest").document(uid).setData(from: profile)
//            onLoadingStatusChanged?(false)
//            onSuccess?()
//        } catch {
//            onLoadingStatusChanged?(false)
//            onError?(error.localizedDescription)
//        }
//    }
    // SignUpViewModel.swift
    func performSignUp() {
        guard let image = profileImage, !userNickName.isEmpty else {
            onError?("缺了大頭照或暱稱")
            return
        }

        onLoadingStatusChanged?(true)

        // 第一步：上傳圖片
        FirebaseManager.shared.uploadImage(image) { [weak self] result in
            switch result {
            case .success(let url):
                // 第二步：建立 Auth 帳號
                self?.createAccount(imageUrl: url.absoluteString)
                
            case .failure(let error):
                self?.onLoadingStatusChanged?(false)
                self?.onError?(error.localizedDescription)
            }
        }
    }

    private func createAccount(imageUrl: String) {
        Auth.auth().createUser(withEmail: userEmail, password: userPassword) { [weak self] result, error in
            if let error = error {
                self?.onLoadingStatusChanged?(false)
                self?.onError?(error.localizedDescription)
                return
            }

            guard let uid = result?.user.uid, let self = self else { return }

            // 準備要寫入的 User 物件
            let newProfile = Users(
                onlineState: true,
                userName: self.userNickName,
                userPortrait: imageUrl,
                location: ["latitude": 0.0, "longitude": 0.0]
            )

            // 第三步：呼叫 FirebaseManager 的 createUsere
            FirebaseManager.shared.createUser(uid: uid, from: newProfile) { [weak self] result in
                self?.onLoadingStatusChanged?(false) // 到這裡終於可以停止轉圈圈了
                
                switch result {
                case .success(let finalUID):
                    print("帳號與資料庫同步成功：\(finalUID)")
                    self?.onSuccess?() // 全部成功，通知 VC 跳轉！
                    
                case .failure(let error):
                    self?.onError?("帳號已建立但資料寫入失敗：\(error.localizedDescription)")
                }
            }
        }
    }
    
    func signIn() {
        // 這裡我們直接使用 ViewModel 裡已經存好的 email 和 password
        guard !userEmail.isEmpty, !userPassword.isEmpty else {
            onLoginError?("Ooops! Make sure you have filled up both account and password")
            return
        }
        
        onLoadingStatusChanged?(true)
        
        FirebaseManager.shared.login(email: userEmail, password: userPassword) { result in
            switch result{
            case .success(let uid):
                print("登入成功，拿到 UID: \(uid)")
                self.onLoginSuccess?()
            case .failure(let error):
                print("登入失敗，原因: \(error.localizedDescription)")
                self.onLoginError?(error.localizedDescription)
            }
        }
    }
//    func performSignUp(nickName: String, image: UIImage) {
//        
//        
//        guard let email = userEmail, let password = userPassword else { return }
//        
//        onLoadingStatusChanged?(true)
//        
//        // 1. 上傳圖片
//        FirebaseManager.shared.uploadImage(image) { [weak self] result in
//            switch result {
//            case .success(let url):
//                // 2. 準備 User 模型
//                let newProfile = Users(
//                    onlineState: true,
//                    userName: nickName,
//                    userPortrait: url.absoluteString,
//                    location: ["latitude": 0.0, "longitude": 0.0]
//                )
//                
//                // 3. 呼叫我們剛剛寫在 Manager 的方法
//                FirebaseManager.shared.signUpUser(email: email, password: password, profile: newProfile) { result in
//                    self?.onLoadingStatusChanged?(false)
//                    switch result {
//                    case .success(let uid):
//                        self?.onSuccess?()
//                    case .failure(let error):
//                        self?.onError?(error.localizedDescription)
//                    }
//                }
//                
//            case .failure(let error):
//                self?.onLoadingStatusChanged?(false)
//                self?.onError?(error.localizedDescription)
//            }
//        }
//    }
    
    func performSignIn(email: String?, password: String?) {
            // 1. 驗證輸入內容
            guard let email = email, !email.isEmpty,
                  let password = password, !password.isEmpty else {
                onLoginError?("Ooops! Make sure you have filled up both account and password")
                return
            }
            
            onLoadingStatusChanged?(true)
            
            // 2. 呼叫 Manager 執行登入
            FirebaseManager.shared.login(email: email, password: password) { [weak self] result in
                self?.onLoadingStatusChanged?(false)
                
                switch result {
                case .success(let uid):
                    print("\(uid) 登入成功")
                    self?.onLoginSuccess?()
                    
                case .failure(let error):
                    print("登入失敗: \(error.localizedDescription)")
                    self?.onLoginError?("Ohh, you type wrong account or password, give you one more chance")
                }
            }
        }
}
