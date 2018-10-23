//
//  DiscoverPickupMatchViewController.swift
//  yard
//
//  Created by wen on 2018/4/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupMatchViewController: BaseViewController {

    var user: User!
    var matchIndex: Int = 0
    var backgroundImageView: UIImageView!
    
    var dataSource: PickupMatch!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var matchView: PickupMatchView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "第\(matchIndex)关"
        
        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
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
    }
    
    func loadData() {
        view.toggleSpinView(spinView, visible: true)
        PickupService.loadPickupMatch(uid: user.id, index: matchIndex).then{ result -> Void in
            self.dataSource = result
            self.render()
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func render() {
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
        matchView?.dataSource = dataSource
        matchView?.render()
        matchView?.done = { _ -> Void in
            self.nextMatch()
        }
        
        view.bringSubview(toFront: spinView.component)
    }
    
    func nextMatch() {
        _ = PickupService.passPickupMatch(uid: user.id, index: matchIndex)
        matchIndex += 1
        navigationBar.topItem?.title = "第\(matchIndex)关"
        loadData()
    }
}


