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
    

        
    private func updateUserPortraitInFirestore(url: String, selectedImage: UIImage) {
            // 把原本那段 database.collection... 搬到這裡
            
        }
    
    func updateAndSavePortrait(image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        firebaseManager.uploadImage(image){ result in
            switch result {
            case .success(let url):
                
                // url 轉 string
                let selectedImageUrlString = url.absoluteString
                
                // modify firebase data
                database.collection("userTest").document(currentUserUID).getDocument { documentSnapshot, error in
                    
                    guard let documentSnapshot,
                          documentSnapshot.exists,
                          var user = try? documentSnapshot.data(as: Users.self)
                    else {
                        return
                    }
                    
                    user.userPortrait = selectedImageUrlString
                    
                    // 修改 firebase 上大頭貼資料
                    do {
                        try database.collection("userTest").document(currentUserUID).setData(from: user)
                    } catch {
                        print(error)
                    }
                }
                
            case .failure(let error):
                print(error)
                
            }
        }
    }

    
}
