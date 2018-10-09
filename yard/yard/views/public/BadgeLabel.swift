//
//  BadgeLabel.swift
//  yard
//
//  Created by wen on 2018/10/9.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class BadgeLabel: UILabel {
    
    var count: Int = 0 {
        didSet {
            if count > 0 {
                isHidden = false
                text = "  \(count)  "
            } else {
                isHidden = true
                text = ""
            }
        }
    }

    override init(frame: CGRect) {
        let frame = frame == .zero ? CGRect(x: 0, y: 0, width: 0, height: 18) : frame
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        font = Theme.font.text.withSize(12)
        textColor = Theme.textColor.white
        layer.backgroundColor = Theme.color.red.cgColor
        setCornerRadius(9)
        isHidden = true
    }
}
