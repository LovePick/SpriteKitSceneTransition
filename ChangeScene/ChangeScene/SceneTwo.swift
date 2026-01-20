//
//  SceneTwo.swift
//  ChangeScene
//
//  Created by Supapon Pucknavin on 20/1/2569 BE.
//

import SpriteKit
import GameplayKit


class SceneTwo: SKScene {
    override func didMove(to view: SKView) {
        self.backgroundColor = SKColor.green
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        transitionToSceneOne()
    }
    
    func transitionToSceneOne() {
        if let scene = GameScene(fileNamed: "GameScene") {
            // Set the scale mode to scale to fit the window
            scene.scaleMode = .aspectFill
            
            // Present the scene
            self.view?.presentScene(scene, transition: .fade(withDuration: 0.5))
        }
    }
}
