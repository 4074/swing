//
//  PickupGameViewController.swift
//  yard
//
//  Created by wen on 2018/10/22.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import SpriteKit

class PickupGameViewController: BaseViewController {
    
    var gameScene: PickupGameScene!
    
    override func loadView() {
        view = SKView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let view = self.view as! SKView? {
            gameScene = PickupGameScene()
            gameScene.size = view.frame.size
            gameScene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            gameScene.scaleMode = .aspectFill
            view.presentScene(gameScene)
            
            view.ignoresSiblingOrder = true
            
            view.showsFPS = true
            view.showsNodeCount = true
        }
    }
    
    override var shouldAutorotate: Bool {
        return true
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
}
