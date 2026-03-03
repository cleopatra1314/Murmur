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
    
    // MARK: - Post 相關 (範例)
//        func fetchUserPosts(uid: String, completion: @escaping (Result<[Post], Error>) -> Void) {
//            db.collection("posts").whereField("authorID", isEqualTo: uid).getDocuments { snapshot, error in
//                // 處理抓取貼文邏輯...
//            }
//        }
        
        // MARK: - 圖片上傳
        func uploadImage(_ image: UIImage, path: String, completion: @escaping (Result<URL, Error>) -> Void) {
            // 將原本寫在 VC 的 uploadPhoto 邏輯搬進來
        }
    
}
