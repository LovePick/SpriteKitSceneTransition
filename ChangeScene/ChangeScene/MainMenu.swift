//
//  MainMenu.swift
//  ChangeScene
//
//  Created by Supapon Pucknavin on 20/1/2569 BE.
//

import SpriteKit

class MainMenu: SKScene {
    override func didMove(to view: SKView) {
        print("Inside Main Menu")
        self.backgroundColor = SKColor.red
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch == touches.first {
                print("Going to gamseplay scene")
                ACTManager.share.transition(formScene: self, toScene: .GamePlay)
            }
        }
    }
}
