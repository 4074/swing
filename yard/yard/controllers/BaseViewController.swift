//
//  BaseViewController.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class BaseViewController: UIViewController {

    var navigationBar: UINavigationBar!
    var backButton: UIBarButtonItem?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
    }
    
    func initNavigationBar(title: String = "", withBack: Bool = true) {
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: title.isEmpty ? (self.title ?? "") : title)
        if withBack {
            backButton = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        }
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }

}
