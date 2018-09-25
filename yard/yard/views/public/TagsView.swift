//
//  TagsView.swift
//  yard
//
//  Created by wen on 2018/9/25.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class TagsView: UIView {
    var labels: [UILabel] = []
    var blurViews: [UIVisualEffectView] = []
    var textColor: UIColor = Theme.textColor.white
    var labelBackgroundColor: UIColor = .clear
    var hasBlur: Bool = false
    
    func render(data: [String]) {
        for label in labels {
            label.removeFromSuperview()
        }
        labels = []
        for view in blurViews {
            view.removeFromSuperview()
        }
        blurViews = []
        
        var width: CGFloat = 0
        for text in data {
           
            let label = UILabel()
            label.font = Theme.font.text.withSize(10)
            label.textColor = textColor
            label.text = text
            label.setCornerRadius(8)
            label.textAlignment = .center
            label.backgroundColor = labelBackgroundColor
            
            let textWidth = text.width(withConstrainedHeight: 16, font: label.font!) + 12
            width += textWidth
            
            self.addSubview(label)
            label.snp.makeConstraints { (make) in
                make.centerY.equalToSuperview()
                make.height.equalTo(16)
                make.width.equalTo(textWidth)
                if let last = labels.last {
                    make.leading.equalTo(last.snp.trailing).offset(4)
                    width += 4
                }
            }
            labels.append(label)
            
            if hasBlur {
                let blurEffect = UIBlurEffect(style: .light)
                let blurEffectView = UIVisualEffectView(effect: blurEffect)
                self.addSubview(blurEffectView)
                blurEffectView.setCornerRadius(8)
                blurEffectView.snp.makeConstraints { (make) in
                    make.edges.equalTo(label)
                }
                self.sendSubview(toBack: blurEffectView)
                blurViews.append(blurEffectView)
            }
            
        }
        
        frame = CGRect(x: frame.minX, y: frame.minY, width: width, height: 16)
    }
}
