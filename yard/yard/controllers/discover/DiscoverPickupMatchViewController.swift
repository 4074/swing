//
//  DiscoverPickupMatchViewController.swift
//  yard
//
//  Created by wen on 2018/4/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import LCActionSheet

class DiscoverPickupMatchViewController: BaseViewController {

    var user: User!
    var matchIndex: Int = 0
    var backgroundImageView: UIImageView!
    
    var dataSource: PickupMatch?
    var matchView: PickupMatchView?
    var doneView: PickupMatchDoneView!
    
    var textColor = DiscoverPickupListViewController.textColor

    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        loadData()
    }
    
    func initView() {
        view.layer.masksToBounds = true
        initNavigationBar(title: "第\(matchIndex)关", withBack: false)
        let closeButton = Shaper.addCloseButton(navigationBar, action: #selector(handleClose))
        closeButton.tintColor = textColor
        
        PickupService.addBackgroundView(view: view)
        navigationBar.barTintColor = .clear
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: textColor]
        backButton?.tintColor = textColor
        view.bringSubviewToFront(navigationBar)
        
        view.addLoadingView()

        doneView = PickupMatchDoneView(frame: view.bounds)
        view.addSubview(doneView)
        doneView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        doneView.didNext = {
            self.nextMatch()
        }
    }
    
    func loadData() {
        view.showLoadingView()
        PickupService.loadPickupMatch(uid: user.id, index: matchIndex).map{ result -> Void in
            self.dataSource = result
            self.render()
            PickupService.startTime[result.index] = Int(Date().timeIntervalSince1970)
            }.catch{ error in
                
            }.finally {
                self.view.hideLoadingView()
        }
    }
    
    func render() {
        guard let match = dataSource else {
            return
        }
        if let m = matchView {
            m.removeFromSuperview()
        }
        matchView = PickupMatchView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 200))
        view.addSubview(matchView!)
        matchView?.snp.makeConstraints({ (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navigationBar.snp.bottom).offset(32)
            make.bottom.equalToSuperview()
        })
        matchView?.dataSource = match
        matchView?.render()
        matchView?.done = { _ -> Void in
            UIImpactFeedbackGenerator().impactOccurred()
            if let index = PickupService.Store.matches.firstIndex(where: { (item) -> Bool in
                item.index == match.index
            }) {
                PickupService.Store.matches[index].got = true
                self.dataSource?.got = true
                NotificationCenter.default.post(name: NotificationName.pickup.pass, object: nil)
                _ = PickupService.passPickupMatch(uid: self.user.id, index: index + 1)
            }
            
            var second: Int?
            if let start = PickupService.startTime[match.index] {
                second = Int(Date().timeIntervalSince1970) - start
            }
            self.doneView.toggle(visible: true, second: second)
        }
        matchView?.fail = {
            self.toast(message: "答案错误", type: .error)
        }
        
        view.bringSubviewToFront(doneView)
    }
    
    func nextMatch() {
        matchIndex += 1
        navigationBar.topItem?.title = "第\(matchIndex)关"
        loadData()
    }
    
    @objc
    func handleClose() {
        if dataSource == nil || dataSource!.got == true {
            dismiss(animated: true, completion: nil)
            return
        }
        
        Shaper.createActionSheet(controller: self, title: "确定退出吗？", buttons: ["退出"], didSelected: { (index) in
            
            if index == 1 {
                self.dismiss(animated: true, completion: nil)
            }
            
        }, style: .destructive)
        

    }
}


