//
//  FavoriteListViewController.swift
//  yard
//
//  Created by wen on 2018/8/9.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteListViewController: BaseViewController {

    var tabControl: UTabColorControl!
    var modes = ["我的诗单", "关注的诗单"]
    var dataStatus: [Bool] = [false, false]
    var addButton: UIBarButtonItem!
    
    var modeWidth = DeviceInfo.resolution.width
    
    var mineTableView: FavoriteListTableView!
    var focusTableView: FavoriteListTableView!
    
    var mineFavorite: [FavoriteItem] = []
    var focusFavorite: [FavoriteItem] = []
    
    var hasDidDisappear: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData(index: 0)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if hasDidDisappear {
            loadData(index: 0, force: true)
            loadData(index: 1, force: true)
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        hasDidDisappear = true
    }

    func initView() {
        title = "诗单"
        initNavigationBar()
        
        addButton = UIBarButtonItem(title: "添加", style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.tint
        addButton.setTitleTextAttributes([NSAttributedStringKey.font: Theme.font.text.withSize(16)], for: .normal)
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        tabControl = UTabColorControl()
        tabControl.spacing = 0
        tabControl.itemWidth = view.frame.width / 2
        tabControl.items = modes
        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(32)
        }
//        tabControl.renderShadow()
        tabControl.setFont(Theme.font.text.withSize(14))
        tabControl.addTarget(self, action: #selector(self.handleSegmentedChange), for: .valueChanged)
        
        mineTableView = FavoriteListTableView()
        view.addSubview(mineTableView)
        mineTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        mineTableView.didSelected = handleDidSelected
        
        focusTableView = FavoriteListTableView()
        view.addSubview(focusTableView)
        focusTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        focusTableView.isHidden = true
        focusTableView.didSelected = handleDidSelected
        
        view.bringSubview(toFront: tabControl)
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }
    
    func loadData(index: Int, force: Bool = false) {
        guard let user = AuthServive.user else {
            return
        }
        if !force && dataStatus[index] {
            return
        }
        
        view.showLoadingView()
        if index == 0 {
            
            _ = MineService.loadPoetryFavoriteList(uid: user.id).then{ result -> Void in
                self.mineFavorite = result
                self.mineTableView.data = result
                self.dataStatus[index] = true
                }.catch{ error in
                    self.view.showErrorView(error: error, retry: {
                        self.loadData(index: index, force: force)
                    })
                }.always {
                    self.view.hideLoadingView()
            }
            
        } else {
            
            _ = MineService.loadFollowFavoriteList(uid: user.id).then{ result -> Void in
                self.focusFavorite = result
                self.focusTableView.data = result
                self.dataStatus[index] = true
                }.catch{ error in
                    self.view.showErrorView(error: error, retry: {
                        self.loadData(index: index, force: force)
                    })
                }.always {
                    self.view.hideLoadingView()
            }
            
        }
    }
    
    @objc
    func create() {
        if tabControl.selectedIndex == 0 {
            let controller = FavoriteEditorViewController()
            present(controller, animated: true, completion: nil)
        } else {
            
            let controller = FavoriteFollowViewController()
            let nc = UINavigationController(rootViewController: controller)
            nc.isNavigationBarHidden = true
            present(nc, animated: true, completion: nil)
        }
    }
    
    func handleDidSelected(_ favorite: FavoriteItem) {
        let controller = FavoriteDetailViewController()
        controller.favorite = favorite
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func handleSegmentedChange() {
        let index = tabControl.selectedIndex
        mineTableView.isHidden = index != 0
        focusTableView.isHidden = index != 1
        loadData(index: index)
        addButton.title = ["添加", "关注"][index]
    }
}
