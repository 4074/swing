//
//  BaseViewController.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import UToast

class BaseViewController: UIViewController {

    var navigationBar: UINavigationBar!
    var navigationMockView: UIView?
    var backButton: UIBarButtonItem?
    var isReAppear: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.color.content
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
        if #available(iOS 26.0, *) {
            return
        }
        let mockView = UIView()
        navigationMockView = mockView
        view.addSubview(mockView)
        mockView.snp.makeConstraints { (make) in
            make.edges.equalTo(navigationBar)
        }
        Shaper.renderShadow(view: mockView)
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @discardableResult
    func toast(message: String, type: UToastViewType = .success) -> UToastView {
        let toast = UToastView(frame: CGRect(x: 0, y: Consts.height.navigationBar, width: view.frame.width, height: 0))
        
        for t in [UToastViewType.warn, .success, .info, .error] {
            if let g = toast.colors[t] {
                toast.colors[t]?.background = g.background.withAlphaComponent(0.94)
            }
        }
        
        view.addSubview(toast)
        if #available(iOS 26.0, *) {
            toast.layer.zPosition = 10
        }
        toast.render(message: message, type: type, duration: nil)
        
        return toast
    }

    func toast(error: Error) {
        let e = UError(error: error)
        let message = e.message + (e.type == .custom ? "" : "，请稍后重试")
        toast(message: message, type: .error)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        
        if let prev = previousTraitCollection?.userInterfaceStyle, prev != traitCollection.userInterfaceStyle {
            renderTheme()
        }
    }
    
    func renderTheme() {}
}
