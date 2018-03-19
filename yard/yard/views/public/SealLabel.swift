//
//  SealLabel.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class SealLabel: UILabel {
    var rect = CGRect(x: 0, y: 0, width: 20, height: 20)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    init() {
        super.init(frame: rect)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.font = UIFont.boldSystemFont(ofSize: 14)
        self.backgroundColor = Theme.color.red
        self.textAlignment = .center
        self.textColor = Theme.textColor.white
        self.text = "院"
        
        self.layer.cornerRadius = 2
        self.layer.masksToBounds = true
    }
}
