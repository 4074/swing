//
//  DefaultNavigationBar.swift
//  huanono
//
//  Created by wen on 2017/12/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit

class DefaultNavigationBar: UINavigationBar {
    var contentOffset: CGFloat?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        for subview in subviews {
            let stringFromClass = NSStringFromClass(subview.classForCoder)
            if stringFromClass.contains("BarBackground") {
                subview.frame = self.bounds
            } else if stringFromClass.contains("UINavigationBarContentView") {
                let y = contentOffset ?? Consts.height.statusBar
                subview.frame = CGRect(x: 0, y: y, width: subview.frame.width, height: subview.frame.height)
            }
        }
    }
}
