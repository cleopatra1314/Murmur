//
//  SignUpViewModel.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/6.

import UIKit
import FirebaseAuth

class SignUpViewModel {
    
    // 狀態回報
    var onLoadingStatusChanged: ((Bool) -> Void)?
    var onSuccess: (() -> Void)?
    var onError: ((String) -> Void)?
    
    // 暫存來自上個頁面的資料
    var userEmail: String?
    var userPassword: String?
    
    func signUp(nickName: String, image: UIImage) {
        guard let email = userEmail, let password = userPassword else {
            onError?("註冊資訊不完整")
            return
        }
        
        onLoadingStatusChanged?(true)
        
        // Step 1: 上傳頭像
        FirebaseManager.shared.uploadImage(image) { [weak self] result in
            switch result {
            case .success(let url):
                // Step 2: 創建 Auth 會員
                self?.createAuthUser(email: email, password: password, nickName: nickName, imageUrl: url.absoluteString)
            case .failure(let error):
                self?.onLoadingStatusChanged?(false)
                self?.onError?(error.localizedDescription)
            }
        }
    }
    
    private func createAuthUser(email: String, password: String, nickName: String, imageUrl: String) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                self?.onLoadingStatusChanged?(false)
                self?.onError?(error.localizedDescription)
                return
            }
            
            guard let uid = result?.user.uid else { return }
            
            // Step 3: 初始化 Firestore 使用者資料
            let userProfile = Users(
                onlineState: true,
                userName: nickName,
                userPortrait: imageUrl,
                location: ["latitude": 0.0, "longitude": 0.0]
            )
            
            self?.saveUserToFirestore(uid: uid, profile: userProfile)
        }
    }
    
    private func saveUserToFirestore(uid: String, profile: Users) {
        // 這裡可以使用之前學到的 setData(from: profile)
        do {
            try database.collection("userTest").document(uid).setData(from: profile)
            onLoadingStatusChanged?(false)
            onSuccess?()
        } catch {
            onLoadingStatusChanged?(false)
            onError?(error.localizedDescription)
        }
    }
    
    func performSignUp(nickName: String, image: UIImage) {
        
        
        guard let email = userEmail, let password = userPassword else { return }
        
        onLoadingStatusChanged?(true)
        
        // 1. 上傳圖片
        FirebaseManager.shared.uploadImage(image) { [weak self] result in
            switch result {
            case .success(let url):
                // 2. 準備 User 模型
                let newProfile = Users(
                    onlineState: true,
                    userName: nickName,
                    userPortrait: url.absoluteString,
                    location: ["latitude": 0.0, "longitude": 0.0]
                )
                
                // 3. 呼叫我們剛剛寫在 Manager 的方法
                FirebaseManager.shared.signUpUser(email: email, password: password, profile: newProfile) { result in
                    self?.onLoadingStatusChanged?(false)
                    switch result {
                    case .success(let uid):
                        // FirebaseManager.currentUserUID = uid //TODO: 這邊需要儲存全域 UID 嗎?
                        self?.onSuccess?()
                    case .failure(let error):
                        self?.onError?(error.localizedDescription)
                    }
                }
                
            case .failure(let error):
                self?.onLoadingStatusChanged?(false)
                self?.onError?(error.localizedDescription)
            }
        }
    }
    
    
}
