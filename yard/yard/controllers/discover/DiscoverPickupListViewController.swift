//
//  DiscoverPickupViewController.swift
//  yard
//
//  Created by wen on 2018/4/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupListViewController: BaseViewController {

    var collectionView: DiscoverPickupListCollectionView!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var dataSource = [PickupMatch]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "诗词消消消"
        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
        collectionView = DiscoverPickupListCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        collectionView.didChange = matchDidSelected
        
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
        PickupService.loadPickupMatchList().then{ result -> Void in
            self.dataSource = result
            self.renderView()
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView() {
        collectionView.data = dataSource
    }
    
    func matchDidSelected(_ match: PickupMatch) {
        if let user = AuthServive.user {
            let controller = DiscoverPickupMatchViewController()
            controller.matchIndex = match.index
            controller.user = user
            navigationController?.pushViewController(controller, animated: true)
        } else {
            present(LoginViewController(), animated: true, completion: nil)
        }
    }
}
