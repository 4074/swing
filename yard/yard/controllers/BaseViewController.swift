//
//  BaseViewController.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import Toast_Swift

class BaseViewController: UIViewController {

    var navigationBar: UINavigationBar!
    var navigationMockView: UIView!
    var backButton: UIBarButtonItem?
    var isReAppear: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        isReAppear = true
    }
    
    override func didReceiveMemoryWarning() {
        unlisten()
    }
    
    func unlisten() {
        NotificationCenter.default.removeObserver(self)
    }
    
    func initNavigationBar(title: String = "", withBack: Bool = true) {
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: title.isEmpty ? (self.title ?? "") : title)
        if withBack {
            backButton = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        }
    }
    
    func addNavigationBarShadow() {
        navigationMockView = UIView()
        view.addSubview(navigationMockView)
        navigationMockView.snp.makeConstraints { (make) in
            make.edges.equalTo(navigationBar)
        }
        Shaper.renderShadow(view: navigationMockView)
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }
    
    func displayToast(message: String) {
        var style = ToastStyle()
        style.backgroundColor = Theme.color.toastBackground
        self.view.makeToast(
            message,
            duration: 2,
            point: CGPoint(x: self.view.frame.width / 2, y: self.view.frame.height / 2 - 120),
            title: nil,
            image: nil,
            style: style,
            completion: nil
        )
    }

}
