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
import FirebaseAuth
import MapKit

class FirebaseManager {
    
    static let shared = FirebaseManager() // 單例模式，全域共用
    let database = Firestore.firestore()
    private let storage = Storage.storage()
    
    private init() {} // 防止外部再次建立實體
    
    static var currentUserUID: String {
        return Auth.auth().currentUser?.uid ?? "5r0AIpP3xyVI2ddnQg0DkFnMfOn2"
        // 原本使用的預設uid"djDaiZAAUtYCPMDr0JdqTtihUN02"，但不知道是誰的
    }
    
    // 通用的更新資料方法
    func updateUserData(uid: String, data: [String: Any], completion: @escaping (Error?) -> Void) {
        database.collection("userTest").document(uid).setData(data, merge: true, completion: completion)
    }
}

// MARK: - Map 相關
extension FirebaseManager {
    
    // 更新線上狀態
    func updateOnlineState(_ isOnline: Bool) {
        database.collection("userTest").document(FirebaseManager.currentUserUID).setData([
            "onlineState": isOnline
        ], merge: true)
    }
    
    // 獲取地圖留言 (LocationMessage 使用)
        func fetchMurmurs(completion: @escaping (Result<[Murmurs], Error>) -> Void) {
            database.collection("murmurTest").getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                let murmurs = snapshot?.documents.compactMap { try? $0.data(as: Murmurs.self) } ?? []
                completion(.success(murmurs))
            }
        }
        
        // 獲取附近用戶 (NearbyUsers 使用)
        func fetchNearbyUsers(completion: @escaping (Result<[Users], Error>) -> Void) {
            database.collection("userTest").getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                let users = snapshot?.documents.compactMap { try? $0.data(as: Users.self) } ?? []
                completion(.success(users))
            }
        }
    }

// MARK: - Murmur 相關
extension FirebaseManager {
    
    func createMurmur(murmurData: [String: Any], completetion: @escaping () -> Void) {
        
        // 在總 murmurTest 新增資料
        let documentReference = database.collection("murmurTest").document()
        documentReference.setData(murmurData)
        
        // 在目前用戶的 postedMurmur 新增資料
        database.collection("userTest").document(FirebaseManager.currentUserUID).collection("postedMurmurs").document(documentReference.documentID).setData(murmurData) { error in
            completetion()
            }
    }
//    func fetchMurmurData(userID: String, completion: @escaping (Result<[Murmurs], Error>) -> Void) {
//        
//        database.collection("userTest").document(userID).collection("postedMurmurs").order(by: "createTime", descending: true).addSnapshotListener { querySnapshot, error in
//            
//            guard let querySnapshot else {
//                print("fetchMurmurData", error)
//                return
//            }
//            
//            let murmurs = querySnapshot.documents.compactMap { querySnapshot in
//                do {
//                    return try querySnapshot.data(as: Murmurs.self)
//                    
//                } catch {
//                    print("fetchMurmurData", error)
//                    return nil
//                }
//            }
//            
//        }
//    }
    
    // 使用者發布過的貼文監聽器
        func listenToPostedMurmurs(completion: @escaping (Result<[Murmurs], Error>) -> Void) -> ListenerRegistration? {
            
            // 返回這個 ListenerRegistration，以便 VC 在 deinit 時可以 remove 它（如果需要）
            return database.collection("userTest")
                .document(FirebaseManager.currentUserUID)
                .collection("postedMurmurs")
                .order(by: "createTime", descending: true)
                .addSnapshotListener { querySnapshot, error in
                    
                    if let error = error {
                        completion(.failure(error))
                        return
                    }
                    
                    guard let documents = querySnapshot?.documents else {
                        completion(.success([]))
                        return
                    }
                    
                    let murmurs = documents.compactMap { snapshot in
                        try? snapshot.data(as: Murmurs.self)
                    }
                    
                    completion(.success(murmurs))
                }
        }
        
        // 刪除貼文的方法也一併搬過來，保持邏輯統一
        func deleteMurmur(murmurId: String, completion: @escaping (Error?) -> Void) {
            
            let batch = database.batch()
            let userMurmurRef = database.collection("userTest").document(FirebaseManager.currentUserUID).collection("postedMurmurs").document(murmurId)
            let globalMurmurRef = database.collection("murmurTest").document(murmurId)
            
            batch.deleteDocument(userMurmurRef)
            batch.deleteDocument(globalMurmurRef)
            
            batch.commit { error in
                completion(error)
            }
        }
    
}

// MARK: - Profile 相關
extension FirebaseManager {
    
    func fetchUserData(userID: String, completion: @escaping (Result<Users, Error>) -> Void) {
        database.collection("userTest").document(userID).getDocument { documentSnapshot, error in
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
        let data = ["userPortrait": url.absoluteString]
        
        // 直接使用 merge，不需要先 getDocument
        database.collection("userTest").document(FirebaseManager.currentUserUID).setData(data, merge: true) { error in
            completion(error)
        }
    }
    
    func updateLocation(coordinate: CLLocationCoordinate2D?) {
        guard let lat = coordinate?.latitude, let lng = coordinate?.longitude else { return }
        
        let data: [String: Any] = [
            "location": ["latitude": lat, "longitude": lng]
        ]
        
        FirebaseManager.shared.database.collection("userTest").document(FirebaseManager.currentUserUID).setData(data, merge: true) { error in
            if let error = error { print("❌ 更新位置失敗: \(error)") }
            else { print("✅ 位置已更新: \(lat), \(lng)") }
        }
    }
    
    // MARK: - Post 相關 (範例)
    //        func fetchUserPosts(uid: String, completion: @escaping (Result<[Post], Error>) -> Void) {
    //            db.collection("posts").whereField("authorID", isEqualTo: uid).getDocuments { snapshot, error in
    //                // 處理抓取貼文邏輯...
    //            }
    //        }
    
    // MARK: 上傳到 firestorage 並拿到 captured image URL
//    func uploadImage(_ image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
//        // 1. 確保圖片能轉成 Data
//            guard let imageData = image.jpegData(compressionQuality: 0.3) else {
//                completion(.failure(ImageUploadError.conversionFailed))
//                return
//            }
//
//        let fileReference = Storage.storage().reference().child(UUID().uuidString + ".jpg")
//            
//            fileReference.putData(imageData, metadata: nil) { result in
//                switch result {
//                case .success:
//                    fileReference.downloadURL(completion: completion)
//                case .failure(let error):
//                    completion(.failure(error))
//                    return
//                }
//            }
//    }
    
    func uploadImage(_ image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        // 1. 確保圖片能轉成 Data，並稍微降低品質以提高上傳成功率
        guard let imageData = image.jpegData(compressionQuality: 0.5) else {
            completion(.failure(ImageUploadError.conversionFailed))
            return
        }

        // 2. ✅ 修復：明確指定資料夾路徑 "portraits/"，這能讓 Firebase 更好的管理 Session
        let filename = UUID().uuidString + ".jpg"
        let fileReference = storage.reference().child("portraits").child(UUID().uuidString + ".jpg")
        
        // 3. 設定 Metadata (這能幫助伺服器識別檔案類型，減少 400 錯誤)
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        // 4. 開始上傳
        fileReference.putData(imageData, metadata: metadata) { metadata, error in
            if let error = error {
                // 💡 如果這裡噴 Code 400，代表連線被中斷或重複觸發
                completion(.failure(error))
                return
            }
            
            // 5. 上傳成功，抓取 URL
            fileReference.downloadURL { url, error in
                if let error = error {
                    let nsError = error as NSError
                    print("❌ DownloadURL Error: \(nsError.localizedDescription)")
                    print("❌ Error Code: \(nsError.code)")
                    
                    completion(.failure(error))
                } else if let url = url {
                    completion(.success(url))
                }
            }
        }
    }
    
    //MARK: Users 相關
    func login(email: String, password: String, completion: @escaping (Result<String, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let uid = result?.user.uid else { return }
            
            // 登入成功後，順便更新 Firestore 的 onlineState
            self?.database.collection("userTest").document(uid).setData([
                "onlineState": true
            ], merge: true) { error in
                if let error = error {
                    print("登入失敗", error.localizedDescription ?? "no error?.localizedDescription")
                    //                self.errorLabel.text = "Ohh, you type wrong account or password, give you one more chance"
                    //                // "打錯帳號密碼齁，再給你一次機會"
                    completion(.failure(error))
                } else {
                    print("\(result?.user.uid ?? "") 登入成功")
                    completion(.success(uid))
                }
            }
        }
    }
    
    func signUpUser(email: String, password: String, profile: Users, completion: @escaping (Result<String, Error>) -> Void) {
        // 1. 先創建 Auth 帳號
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let uid = result?.user.uid else { return }
            
            // 2. 帳號創建成功後，直接將 profile 物件寫入 Firestore
            do {
                // 使用我們之前提到的 setData(from:) 自動對應模型
                try self?.database.collection("userTest").document(uid).setData(from: profile)
                completion(.success(uid))
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    /// 將使用者資訊寫入 Firestore
        /// - Parameters:
        ///   - uid: 從 Auth 拿到的唯一識別碼 (Document ID)
        ///   - profile: 封裝好的 Users 模型 (包含暱稱、照片 URL 等)
        ///   - completion: 非同步回報結果
        func createUser(uid: String, from profile: Users, completion: @escaping (Result<String, Error>) -> Void) {
            
            do {
                // 🚀 使用 Codable 寫入：這會自動將 profile 轉換為 Firestore 欄位
                // 指定 collection 為 "userTest"，並以 uid 作為文件名稱
                try database.collection("userTest").document(uid).setData(from: profile) { error in
                    
                    if let error = error {
                        // 網路錯誤或權限問題
                        completion(.failure(error))
                    } else {
                        // 成功寫入，將 uid 傳回給 ViewModel 慶祝
                        completion(.success(uid))
                    }
                }
            } catch let error {
                // 這是處理 Users 模型轉碼成 Firestore 格式失敗時的錯誤
                print("Encoding Error: \(error)")
                completion(.failure(error))
            }
        }
    
}

enum ImageUploadError: Error {
    case conversionFailed      // 圖片轉 Data 失敗
    case invalidPath           // 路徑格式錯誤
    case uploadFailed(Error)    // 上傳過程出錯（包裹原始錯誤）
    case userNotLoggedIn       // 使用者未登入
}
