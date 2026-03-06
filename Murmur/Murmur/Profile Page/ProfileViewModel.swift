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
        let uid = FirebaseManager.currentUserUID // 建議從 AuthManager 取得
        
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
    
//    func updatePortrait(image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
//        FirebaseManager.shared.uploadImage(image, path: "portraits/\(currentUserUID)") { result in
//            switch result {
//            case .success(let url):
//                // 2. 更新 Firestore 裡的 userPortrait 欄位
//                self.firebaseManager.updateUserPortrait(url: url) { error in
//                    if let error = error {
//                        completion(.failure(error))
//                    } else {
//                        completion(.success(url.absoluteString))
//                    }
//                }
//            case .failure(let error):
//                completion(.failure(error))
//            }
//        }
//    }
    
    func updateAndSavePortrait(image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        // 1. 上傳圖片到 Storage
        firebaseManager.uploadImage(image) { [weak self] result in
            switch result {
            case .success(let url):
                // 2. 圖片上傳成功後，更新 Firestore 的連結
                self?.updateFirestorePortrait(url: url, completion: completion)
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    private func updateFirestorePortrait(url: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        FirebaseManager.shared.updateUserPortrait(url: url) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                // ✅ 全部成功，回傳 URL 給 VC 做 Kingfisher 顯示或其他用途
                completion(.success(url))
            }
        }
    }
    
}
