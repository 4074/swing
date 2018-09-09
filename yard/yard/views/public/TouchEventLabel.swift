//
//  TouchEventLabel.swift
//  yard
//
//  Created by wen on 2018/9/9.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class TouchEventLabel: UILabel {

    var activeBackgroundColor: UIColor = Theme.color.grayBorder
    var didSelect: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = true
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesBegan(touches, with: event)
    }
    
    open override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesMoved(touches, with: event)
    }
    
    open override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        _ = onTouch(touch)
        super.touchesCancelled(touches, with: event)
    }
    
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesEnded(touches, with: event)
    }

    func onTouch(_ touch: UITouch) -> Bool {
        switch touch.phase {
        case .began, .moved:
            backgroundColor = activeBackgroundColor
        case .ended:
            handle()
            backgroundColor = .clear
        case .cancelled:
            backgroundColor = .clear
        default:
            break
        }
        return true
    }
    
    func handle() {
        if let d = didSelect {
            d()
        }
    }
}
