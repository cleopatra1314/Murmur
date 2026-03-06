//
//  PostsOfMurmursViewModel.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/6.
//
import Foundation
import FirebaseFirestore

class PostsOfMurmursViewModel {
    
    // 對外唯讀，確保資料只能透過 ViewModel 修改
    private(set) var murmurs: [Murmurs] = []
    
    // 監聽器實例，用來控制何時停止監聽
    private var murmurListener: ListenerRegistration?
    
    // 當資料更新時，通知 VC 的 Closure
    var onDeleteSuccess: (() -> Void)? // 刪除成功的回呼
    var onDataUpdated: (() -> Void)?
    var onError: ((String) -> Void)?

    // MARK: - Actions
    
    func startListening() {
        // 防止重複建立監聽器
        stopListening()
        
        murmurListener = FirebaseManager.shared.listenToPostedMurmurs { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let fetchedMurmurs):
                self.murmurs = fetchedMurmurs
                // 通知 VC 資料更新了
                self.onDataUpdated?()
            case .failure(let error):
                self.onError?(error.localizedDescription)
            }
        }
    }
    
    func stopListening() {
        murmurListener?.remove()
        murmurListener = nil
    }
    
    // 輔助方法：讓 VC 拿資料更方便
    func numberOfItems() -> Int {
        return murmurs.count
    }
    
    func itemAt(index: Int) -> Murmurs {
        return murmurs[index]
    }
    
    func deletePost(at index: Int) {
        // 1. 從陣列中取出對應的貼文 ID
            guard let murmurId = murmurs[index].id else {
                self.onError?("找不到貼文 ID")
                return
            }
            
            // 2. 呼叫 FirebaseManager 的批次刪除方法
            FirebaseManager.shared.deleteMurmur(murmurId: murmurId) { [weak self] error in
                if let error = error {
                    // 3. 處理失敗
                    self?.onError?("刪除失敗：\(error.localizedDescription)")
                } else {
                    // 4. 處理成功
                    // 提示：因為你有 addSnapshotListener，Firebase 刪除後會自動推播新資料
                    // 這裡不需要手動 remove 陣列元素，畫面會自動更新！
                    print("貼文 \(murmurId) 已成功從所有位置刪除")
                    // ✅ 刪除成功，執行回呼
                    self?.onDeleteSuccess?()
                }
            }
    }
}
