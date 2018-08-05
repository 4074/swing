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
    }
    
    func initView() {
        self.viewControllers = [HomeViewController(), DiscoverViewController(), WikiViewController(), MineViewController()]
        let titles = ["今日", "发现", "文库", "我的"]
        let icons: [[String: Ionicons]] = [
            ["default": .iosBrowsersOutline, "selected": .iosBrowsers],
            ["default": .iosChatboxesOutline, "selected": .iosChatboxes],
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
    
}
