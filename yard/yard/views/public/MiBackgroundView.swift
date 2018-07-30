//
//  MiBackgroundView.swift
//  yard
//
//  Created by wen on 2018/4/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class MiBackgroundView: UIView {
    var lineColor: UIColor!
    var borderColor: UIColor!
    var lineWidth: CGFloat!
    var borderWidth: CGFloat!
    var lineLayers = [CALayer]()
    
    init(frame: CGRect, lineColor: UIColor, borderColor: UIColor, lineWidth: CGFloat, borderWidth: CGFloat = 0.6) {
        super.init(frame: frame)
        self.lineColor = lineColor
        self.borderColor = borderColor
        self.lineWidth = lineWidth
        self.borderWidth = borderWidth
        
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.layer.masksToBounds = true
        self.layer.borderColor = borderColor.cgColor
        self.layer.borderWidth = borderWidth
        
        let width = self.frame.width
        let height = self.frame.height
        
        var line = CALayer()
        line.frame = CGRect(x: width / 2, y: -height/2, width: width, height: height * 2)
        line.addDashBorder(lineColor, thickness: lineWidth, dashPattern: [4, 4])
        self.layer.addSublayer(line)
        
        line = CALayer()
        line.frame = CGRect(x: -width/2, y: height / 2, width: width * 2, height: height)
        line.addDashBorder(lineColor, thickness: lineWidth, dashPattern: [4, 4])
        self.layer.addSublayer(line)
    }
}







