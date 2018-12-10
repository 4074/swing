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
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var matchView: PickupMatchView?
    var doneView: PickupMatchDoneView!
    
    var actionSheet: LCActionSheet?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        loadData()
    }
    
    func initView() {
        view.layer.masksToBounds = true
        initNavigationBar(title: "第\(matchIndex)关", withBack: false)
        let closeButton = Shaper.addCloseButton(navigationBar, action: #selector(handleClose))
        closeButton.tintColor = Theme.textColor.black
        
        PickupService.addBackgroundView(view: view)
        navigationBar.barTintColor = .clear
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        navigationBar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.textColor.black]
        backButton?.tintColor = Theme.textColor.black
        view.bringSubview(toFront: navigationBar)
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.spin.color = Theme.color.pickup.cyan
        spinView.component.backgroundColor = .clear
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
        }
        spinView.spin.color = Theme.color.black.withAlphaComponent(0.8)
        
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
        view.toggleSpinView(spinView, visible: true)
        PickupService.loadPickupMatch(uid: user.id, index: matchIndex).then{ result -> Void in
            self.dataSource = result
            self.render()
            PickupService.startTime[result.index] = Int(Date().timeIntervalSince1970)
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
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
            }
            
            var second: Int?
            if let start = PickupService.startTime[match.index] {
                second = Int(Date().timeIntervalSince1970) - start
            }
            self.doneView.toggle(visible: true, second: second)
        }
        
        view.bringSubview(toFront: doneView)
        view.bringSubview(toFront: spinView.component)
    }
    
    func nextMatch() {
        _ = PickupService.passPickupMatch(uid: user.id, index: matchIndex)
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
        
        if actionSheet == nil {
            actionSheet = Shaper.createActionSheet(title: "确定退出吗？", buttons: ["退出"], didSelected: { (index) in
                
                if index == 1 {
                    self.dismiss(animated: true, completion: nil)
                }
                
            }, color: Theme.color.red)
        }
        
        actionSheet!.show()
    }
}


