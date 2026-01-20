//
//  ACTManager.swift
//  ChangeScene
//
//  Created by Supapon Pucknavin on 20/1/2569 BE.
//

import Foundation
import UIKit
import SpriteKit

enum UserDefaultsKeys: String {
    case isFirstLaunch = "isFirstLaunch"
}

class ACTManager {
    enum SceneType {
        case MainMenu
        case GamePlay
    }
    private init() {}
    static let share = ACTManager()
    
    public func launch() {
        firstLuanch()
    }
    
    private func firstLuanch() {
        if !UserDefaults.standard.bool(forKey: UserDefaultsKeys.isFirstLaunch.rawValue) {
            print("This is our first launch")
            
            UserDefaults.standard.set(true, forKey: UserDefaultsKeys.isFirstLaunch.rawValue)
            UserDefaults.standard.synchronize( )
        }
    }
    func transition(formScene: SKScene, toScene: SceneType) {
        guard let scene = getScene(scene: toScene) else { return }
        scene.scaleMode = .aspectFill
        formScene.view?.presentScene(scene, transition: .crossFade(withDuration: 0.5))
    }
    
    func getScene(scene: SceneType) -> SKScene? {
        guard let screenSize: CGSize = UIScreen.current?.bounds.size else { return nil }
        let screenWidth = screenSize.width
        let screenHeight = screenSize.height
        
        switch scene {
        case .MainMenu:
            return MainMenu(size: CGSize(width: screenWidth, height: screenHeight))
        case .GamePlay:
            return Gameplay(size: CGSize(width: screenWidth, height: screenHeight))
        }
    }
}

