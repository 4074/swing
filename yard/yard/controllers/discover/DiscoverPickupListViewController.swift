//
//  DiscoverPickupViewController.swift
//  yard
//
//  Created by wen on 2018/4/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupListViewController: UIViewController {

    var navigationBar: UINavigationBar!
    var collectionView: DiscoverPickupListCollectionView!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var dataSource = [PickupMatch]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadData()
    }
    
    func initView() {
        Shaper.setPickupBackground(view: view)
        
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "关卡地图")
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        navigationBar.backgroundColor = .clear
        navigationBar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.color.pickup.black]
        
        let backButton = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        backButton.tintColor = Theme.color.pickup.cyan
        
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
        DiscoverService.loadPickupMatchList().then{ result -> Void in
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
        let controller = DiscoverPickupMatchViewController()
        controller.matchIndex = match.index
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func goBack() {
        navigationController?.popViewController(animated: true)
    }

}
