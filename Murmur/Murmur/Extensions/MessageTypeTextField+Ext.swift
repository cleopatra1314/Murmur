//
//  MessageTypeTextField+Ext.swift
//  Murmur
//
//  Created by cleopatra on 2026/3/11.
//

import Foundation
import UIKit

extension MessageTypeTextField {
    
    /// 專門給註冊/登入頁面使用的統一格式
    static func authStyle(placeholder: String) -> MessageTypeTextField {
        let textField = MessageTypeTextField()
        
        // 設定基本的 UI 樣式
        textField.placeholder = placeholder
        textField.textColor = .SecondaryDark
        textField.layer.cornerRadius = 12
        textField.backgroundColor = .GrayScale20?.withAlphaComponent(0.9)
        
        // 呼叫你原本寫好的陰影擴充
        textField.layer.addShineShadow()
        
        // 這裡可以統一設定字體或左右間距 (Padding)
        // 例如：textField.font = UIFont(name: "PingFangTC-Regular", size: 16)
        
        return textField
    }
}
