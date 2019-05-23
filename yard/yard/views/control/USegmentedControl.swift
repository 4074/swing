//
//  USegmentedControl.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class USegmentedControl: UISegmentedControl {

    var colors = (normal: Theme.textColor.gray, selected: Theme.textColor.black)
    
    override init(items: [Any]?) {
        super.init(items: items)
        initView()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.setStyle(colors)
    }
    
    func setStyle(_ colors: (normal: UIColor, selected: UIColor)) {
        self.clipsToBounds = true
        
        self.setBackgroundImage(self.getBackgroundImage(UIControl.State(), colors: colors), for: UIControl.State(), barMetrics: .default)
        self.setBackgroundImage(self.getBackgroundImage(.selected, colors: colors), for: .selected, barMetrics: .default)
        
        self.setDividerImage(UIImage(), forLeftSegmentState: UIControl.State(), rightSegmentState: UIControl.State(), barMetrics: .default)
        
        self.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Theme.textColor.gray], for: UIControl.State())
        
        self.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Theme.textColor.black], for: .selected)
    }
    
    func getBackgroundImage(_ state: UIControl.State, colors: (normal: UIColor, selected: UIColor)) -> UIImage {
        let height = self.frame.height == 0 ? 32 : self.frame.height
        let lineHeight: CGFloat = 0.4
        
        var color = colors.selected.cgColor
            
        if state == UIControl.State() {
            color = colors.normal.cgColor
        }
        
        let imageRect = CGRect(x: 0, y: 0, width: 100, height: height)
        let colorRect = CGRect(x: 0, y: height - lineHeight, width: 100, height: lineHeight)
        
        UIGraphicsBeginImageContext(imageRect.size)
        let context = UIGraphicsGetCurrentContext()!
        
        context.setFillColor(color)
        context.fill(colorRect)
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
}
