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
        
        let titles = ["首页", "发现", "百科", "我的"]
        let icons: [[String: Ionicons]] = [
            ["default": .iosHomeOutline, "selected": .iosHome],
            ["default": .iosChatboxesOutline, "selected": .iosChatboxes],
            ["default": .iosBookOutline, "selected": .iosBook],
            ["default": .iosPersonOutline, "selected": .iosPerson]
        ]
        let imageSize = CGSize(width: 28, height: 28)
        
        for (index, item) in self.tabBar.items!.enumerated() {
            let title = titles[index]
            let image = UIImage.ionicon(with: icons[index]["default"]!, textColor: UIColor.orange, size: imageSize)
            let imageSelected = UIImage.ionicon(with: icons[index]["selected"]!, textColor: UIColor.orange, size: imageSize)
            item.title = title
            item.image = image
            item.selectedImage = imageSelected
            item.tag = index
        }
    }
    
}
