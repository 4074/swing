//
//  TabViewController.swift
//  huanono
//
//  Created by wen on 2017/12/15.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit
import IoniconsKit

class TabViewController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
//        refreshMineBadge()
        
        SocketService.onBadge { (badge) in
            if badge.mine.has {
                self.addDotAtTabBarItemIndex(index: 4)
            } else {
                self.removeDotAtTabBarItemIndex(index: 4)
            }
        }
    }
    
    func initView() {
        self.viewControllers = [HomeViewController(), DiscoverViewController(), WikiViewController(), MineViewController()]
        let titles = ["今日", "发现", "文库", "我的"]
        let icons: [[String: Ionicons]] = [
            ["default": .iosBrowsersOutline, "selected": .iosBrowsers],
            ["default": .iosCompassOutline, "selected": .iosCompass],
            ["default": .iosBookOutline, "selected": .iosBook],
            ["default": .iosPersonOutline, "selected": .iosPerson]
        ]
        let imageSize = CGSize(width: 28, height: 28)
        
        tabBar.tintColor = Theme.color.barTint
        tabBar.layer.borderWidth = 0
        tabBar.layer.masksToBounds = true
        tabBar.isTranslucent = false
        tabBar.backgroundColor = Theme.color.white
        for (index, item) in tabBar.items!.enumerated() {
            let title = titles[index]
            let image = UIImage.ionicon(with: icons[index]["default"]!, textColor: UIColor.orange, size: imageSize)
            let imageSelected = UIImage.ionicon(with: icons[index]["selected"]!, textColor: UIColor.orange, size: imageSize)
            item.title = title
            item.image = image
            item.selectedImage = imageSelected
            item.tag = index
        }
        
        let shadowView = UIView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalTo(tabBar)
            make.trailing.equalTo(tabBar)
            make.bottom.equalTo(tabBar)
            make.top.equalTo(tabBar).offset(-0.6)
        }
        shadowView.backgroundColor = Theme.color.lightGrayBorder
        shadowView.layer.shadowColor = Theme.color.lightGrayBorder.cgColor
        shadowView.layer.shadowRadius = 8
        shadowView.layer.shadowOpacity = 0.8
        
        view.bringSubview(toFront: tabBar)
    }
    
    func refreshMineBadge() {
        guard let user = AuthServive.user else {
            return
        }
        MineService.hasBadge(uid: user.id).then{ has -> Void in
            if has {
                self.addDotAtTabBarItemIndex(index: 4)
            } else {
                self.removeDotAtTabBarItemIndex(index: 4)
            }
        }
    }
}

public extension UITabBarController {
    func addDotAtTabBarItemIndex(index: Int, radius: CGFloat = 4, color : UIColor = UIColor.red, text : String? = nil, xOffset: CGFloat = 0, yOffset: CGFloat = 0) {
        
        if index >= tabBar.subviews.count {
            return
        }
        
        let tag = index + 999
        
        removeDotAtTabBarItemIndex(index: index)
        let dotDiameter = radius * 2
        let xOffsetBase = CGFloat(21)
        let yOffsetBase = CGFloat(3)
        
        if text == nil {
            let dot = UIView(frame: CGRect(x: xOffsetBase + xOffset, y: yOffsetBase + yOffset, width: dotDiameter, height: dotDiameter))
            dot.tag = tag
            dot.backgroundColor = color
            dot.layer.cornerRadius = radius
            tabBar.subviews[index].subviews.first?.insertSubview(dot, at: 1)
        } else {
            let label = UILabel(frame: CGRect(x: xOffsetBase + xOffset, y: yOffsetBase + yOffset, width: dotDiameter, height: dotDiameter))
            label.tag = tag
            label.numberOfLines = 1
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.3
            label.text = text!
            tabBar.subviews[index].subviews.first?.insertSubview(label, at: 1)
        }
    }
    
    func removeDotAtTabBarItemIndex(index: Int) {
        if index >= tabBar.subviews.count {
            return
        }
        let tag = index + 999
        if let subviews = tabBar.subviews[index].subviews.first?.subviews {
            for subview in subviews where subview.tag == tag {
                subview.removeFromSuperview()
            }
        }
    }
}
