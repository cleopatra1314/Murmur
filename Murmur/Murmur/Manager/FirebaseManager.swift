//
//  FirebaseManager.swift
//  Murmur
//
//  Created by cleopatra on 2023/7/24.
//

import Foundation
import FirebaseCore
import FirebaseStorage
import FirebaseFirestore

class FirebaseManager {
    
    static let shared = FirebaseManager() // 單例模式，全域共用
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    
    private init() {} // 防止外部再次建立實體
    
    // MARK: - User 相關
    func fetchUserData(userID: String, completion: @escaping (Result<Users, Error>) -> Void) {
        db.collection("userTest").document(userID).getDocument { documentSnapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            do {
                if let user = try documentSnapshot?.data(as: Users.self) {
                    completion(.success(user))
                }
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func updateUserPortrait(url: URL, completion: @escaping (Error?) -> Void) {
        let urlString = url.absoluteString
        
        Firestore.firestore().collection("userTest")
            .document(currentUserUID)
            .updateData(["userPortrait": urlString]) { error in
                completion(error)
            }
    }
    
    
    
    // MARK: - Post 相關 (範例)
    //        func fetchUserPosts(uid: String, completion: @escaping (Result<[Post], Error>) -> Void) {
    //            db.collection("posts").whereField("authorID", isEqualTo: uid).getDocuments { snapshot, error in
    //                // 處理抓取貼文邏輯...
    //            }
    //        }
    
    // MARK: 上傳到 firestorage 並拿到 captured image URL
    func uploadImage(_ image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        // 1. 確保圖片能轉成 Data
            guard let imageData = image.jpegData(compressionQuality: 0.3) else {
                completion(.failure(ImageUploadError.conversionFailed))
                return
            }
//        var nilImage = image
//        if nilImage == nil {
//            nilImage = UIImage(named: "Placeholder.jpg")
//        }
        //            guard let nilImage else {
        //                print("No Image")
        //
        //                nilImage = UIImage(named: "Placeholder.jpg")
        //
        //            }
        let fileReference = Storage.storage().reference().child(UUID().uuidString + ".jpg")
            
            fileReference.putData(imageData, metadata: nil) { result in
                switch result {
                case .success:
                    fileReference.downloadURL(completion: completion)
                case .failure(let error):
                    completion(.failure(error))
                    return
                }
            }
        
    }
    

    
}

enum ImageUploadError: Error {
    case conversionFailed      // 圖片轉 Data 失敗
    case invalidPath           // 路徑格式錯誤
    case uploadFailed(Error)    // 上傳過程出錯（包裹原始錯誤）
    case userNotLoggedIn       // 使用者未登入
}
