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
    
    var currentIndex: Int = 0
    
    let titles = ["今日", "发现", "文库", "我"]
    let icons: [[String: Ionicons]] = [
        ["default": .iosBrowsersOutline, "selected": .iosBrowsersOutline],
        ["default": .iosCompassOutline, "selected": .iosCompassOutline],
        ["default": .iosBookOutline, "selected": .iosBookOutline],
        ["default": .iosPersonOutline, "selected": .iosPersonOutline]
    ]
    let imageSize = CGSize(width: 24, height: 24)
    var shadowView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        delegate = self
        
        AuthServive.loadAdmin()
        SocketService.onBadge { (badge) in
            if badge.mine.has {
                self.addDotAtTabBarItemIndex(index: 4)
            } else {
                self.removeDotAtTabBarItemIndex(index: 4)
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        for s in tabBar.subviews {
            let d = s.description
            if d.contains("_UIBarBackground") {
                s.isHidden = true
                break
            }
        }
    }
    
    func initView() {
        self.viewControllers = [HomeViewController(), DiscoverViewController(), WikiViewController(), MineViewController()]
        
        tabBar.tintColor = Theme.color.barTint
        tabBar.layer.borderWidth = 0
        tabBar.layer.masksToBounds = true
        tabBar.isTranslucent = false
        tabBar.backgroundColor = Theme.color.content
        
        for (index, item) in tabBar.items!.enumerated() {
            let title = titles[index]
            let image = UIImage.ionicon(with: icons[index]["default"]!, textColor: Theme.textColor.b2, size: imageSize).withRenderingMode(.alwaysOriginal)
            let imageSelected = UIImage.ionicon(with: icons[index]["selected"]!, textColor: Theme.color.barTint, size: imageSize).withRenderingMode(.alwaysOriginal)
            item.title = title
            item.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: -4)
            item.image = image
            item.selectedImage = imageSelected
            item.tag = index
            item.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Theme.textColor.b2], for: .normal)
            item.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: Theme.color.barTint], for: .highlighted)
        }
        
//        shadowView = Shaper.createShadowView()
//        view.addSubview(shadowView)
//        shadowView.snp.makeConstraints { (make) in
//            make.leading.equalTo(tabBar)
//            make.trailing.equalTo(tabBar)
//            make.bottom.equalTo(tabBar)
//            make.top.equalTo(tabBar).offset(0)
//        }
//        
        view.bringSubviewToFront(tabBar)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        if let prev = previousTraitCollection?.userInterfaceStyle, prev != traitCollection.userInterfaceStyle {
            renderTheme()
        }
    }
    
    func renderTheme() {
        for (index, item) in tabBar.items!.enumerated() {
            let image = UIImage.ionicon(with: icons[index]["default"]!, textColor: Theme.textColor.b2, size: imageSize).withRenderingMode(.alwaysOriginal)
            let imageSelected = UIImage.ionicon(with: icons[index]["selected"]!, textColor: Theme.color.barTint, size: imageSize).withRenderingMode(.alwaysOriginal)
            item.image = image
            item.selectedImage = imageSelected
        }
        
        shadowView.removeFromSuperview()
        shadowView = Shaper.createShadowView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalTo(tabBar)
            make.trailing.equalTo(tabBar)
            make.bottom.equalTo(tabBar)
            make.top.equalTo(tabBar).offset(0)
        }
        
        view.bringSubviewToFront(tabBar)
    }
}

extension TabViewController: UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if selectedIndex == 0, let c = viewController as? HomeViewController {
            if currentIndex == 0 || c.needRefresh {
                c.scrollToLeft(force: currentIndex == 0)
            }
        }
        currentIndex = selectedIndex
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
            for sub in tabBar.subviews[index].subviews {
                if (String(describing: sub).hasPrefix("<UITabBarSwappableImageView")) {
                    sub.insertSubview(dot, at: 1)
                }
            }
        } else {
            let label = UILabel(frame: CGRect(x: xOffsetBase + xOffset, y: yOffsetBase + yOffset, width: dotDiameter, height: dotDiameter))
            label.tag = tag
            label.numberOfLines = 1
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.3
            label.text = text!
            for sub in tabBar.subviews[index].subviews {
                if (String(describing: sub).hasPrefix("<UITabBarSwappableImageView")) {
                    sub.insertSubview(label, at: 1)
                }
            }
        }
    }
    
    func removeDotAtTabBarItemIndex(index: Int) {
        if index >= tabBar.subviews.count {
            return
        }
        let tag = index + 999
        for sub in tabBar.subviews[index].subviews {
            print(String(describing: sub))
            if (String(describing: sub).hasPrefix("<UITabBarSwappableImageView")) {
                for subview in sub.subviews where subview.tag == tag {
                    subview.removeFromSuperview()
                }
            }
        }
    }
}
