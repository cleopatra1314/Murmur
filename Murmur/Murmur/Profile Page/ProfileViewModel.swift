//
//  ProfileViewModel.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/3.
//

import Foundation
import UIKit


// MVVM 流程：ViewController ➔ ViewModel ➔ FirebaseManager ➔ Firebase雲端
class ProfileViewModel {
    
    private let firebaseManager = FirebaseManager.shared
    var userData: Users?
    
    // 定義一個閉包，當資料更新時呼叫
//    var onDataUpdated: (() -> Void)?
     var didUpdateUserData: ((Users) -> Void)?
    
    func loadData() {
        let uid = currentUserUID // 建議從 AuthManager 取得
        
        firebaseManager.fetchUserData(userID: uid) { [weak self] result in
            switch result {
            case .success(let user):
                self?.userData = user
                self?.didUpdateUserData // 通知 VC 更新 UI
            case .failure(let error):
                print("抓取失敗: \(error)")
            }
        }
    }
    
//    func updateProfileImage(_ image: UIImage) {
//            uploadPhoto(image: image) { [weak self] result in
//                if case .success(let url) = result {
//                    self?.updateUserPortraitInFirestore(url: url.absoluteString)
//                }
//            }
//        }
        
        private func updateUserPortraitInFirestore(url: String) {
            // 把原本那段 database.collection... 搬到這裡
        }
    
}
