//
//  DiscoverPickupViewController.swift
//  yard
//
//  Created by wen on 2018/4/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import VisualEffectView

class DiscoverPickupListViewController: BaseViewController {

    var collectionView: DiscoverPickupListCollectionView!
    static let textColor: UIColor = UIColor.fromHexString("#333")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadData()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handlePass), name: NotificationName.pickup.pass, object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if isReAppear {
            renderView()
        }
    }
    
    func initView() {
        initNavigationBar()
        
        PickupService.addBackgroundView(view: view)
        navigationBar.barTintColor = .clear
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: DiscoverPickupListViewController.textColor]
        backButton?.tintColor = DiscoverPickupListViewController.textColor
        view.bringSubviewToFront(navigationBar)
        
        collectionView = DiscoverPickupListCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        collectionView.backgroundColor = .clear
        collectionView.didChange = matchDidSelected
        
        let l = view.addLoadingView()
        l.backgroundColor = nil
        l.snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        let e = view.addErrorView()
        e.backgroundColor = nil
        e.snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        e.plate.isHidden = true
        e.label.textColor = DiscoverPickupListViewController.textColor
    }
    
    @objc
    func handlePass() {
        renderView()
    }
    
    func loadData() {
        view.showLoadingView()
        PickupService.loadPickupMatchList().map{ result -> Void in
            self.renderView()
            }.catch{ error in
                self.view.showErrorView(error: error, retry: {
                    self.loadData()
                })
            }.finally {
                self.view.hideLoadingView()
        }
    }
    
    func renderView() {
        collectionView.data = PickupService.Store.matches
    }
    
    func matchDidSelected(_ match: PickupMatch?) {
        guard let match = match else {
            toast(message: "未解锁", type: .warn)
            return
        }
        
        if let user = AuthServive.user {
            let controller = DiscoverPickupMatchViewController()
            controller.matchIndex = match.index
            controller.user = user
            controller.modalPresentationStyle = .overFullScreen
            present(controller, animated: true, completion: nil)
        } else {
            let controller = LoginViewController()
            controller.didDisappear = { b in
                if b {
                    self.loadData()
                }
            }
            LoginViewController.present(parent: self, controller: controller)
        }
    }
}
