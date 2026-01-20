//
//  Extention.swift
//  ChangeScene
//
//  Created by Supapon Pucknavin on 20/1/2569 BE.
//

import Foundation
import UIKit
import SpriteKit

extension UIWindow {
    static var current: UIWindow? {
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                if window.isKeyWindow { return window }
            }
        }
        return nil
    }
}


extension UIScreen {
    static var current: UIScreen? {
        UIWindow.current?.screen
    }
}

extension SKShapeNode {
    /// เช็คว่าจุดใน scene อยู่ "ข้างใน path" ของ SKShapeNode จริง ๆ (ไม่ใช่แค่ bounding box)
    func containsPointInPath(_ scenePoint: CGPoint, in scene: SKScene) -> Bool {
        // แปลงจุดจาก scene -> node local coordinate
        let localPoint = scene.convert(scenePoint, to: self)

        // path ของ SKShapeNode เป็น local coordinate อยู่แล้ว
        guard let cgPath = self.path else { return false }

        // ถ้า node มี xScale/yScale ให้เอามาคิดด้วย (ที่นี่ทำให้รองรับ scale)
        var t = CGAffineTransform(scaleX: self.xScale, y: self.yScale)

        return cgPath.contains(localPoint, using: .winding, transform: t)
    }
}
