//
//  HomeViewModel.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/5.
//

import Foundation
import MapKit
import FirebaseStorage

class HomeViewModel {
    //    private let firebaseManager = FirebaseManager.shared
    private var timer: Timer?
    var latestCoordinate: CLLocationCoordinate2D?
    var didCreateMurmurPost: (() -> Void)?
    var murmurData: [String : Any]?
    
    func createMurmur() {
        guard let data = murmurData else { return }
        FirebaseManager.shared.createMurmur(murmurData: data) {
            self.didCreateMurmurPost
        }
    }
    
    // 開始 120 秒一次的循環更新
    func startLocationUpdateTimer() {
        stopTimer()
        // 第一次立即更新
        updateFirebaseLocation(coordinate: latestCoordinate)
        
        timer = Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.updateFirebaseLocation(coordinate: self.latestCoordinate)
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateFirebaseLocation(coordinate: CLLocationCoordinate2D?) {
        FirebaseManager.shared.updateLocation(coordinate: coordinate)
    }
    
    func updateOnlineStatus(_ isOnline: Bool) {
            FirebaseManager.shared.updateOnlineState(isOnline)
        }
    
}
