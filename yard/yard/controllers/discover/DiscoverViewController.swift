//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverViewController: UIViewController {
    
    var navigationBar: UINavigationBar!

    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    func initView() {
//        view.backgroundColor = Theme.color.grayBackground
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
//        print(navigationBar.shadowImage)
        
    }
}
