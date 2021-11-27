//
//  MineFollowViewController.swift
//  yard
//
//  Created by wen on 2018/9/28.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class MineFollowViewController: BaseViewController {

    var user: User!
    var dataSource: [[UserForFollow]] = []
    var tabControl: UTabColorControl!
    var tableView: UserFollowListTableView!
    
    var defaultIndex: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
        let selfText = AuthServive.getSelfText(u: user)
        tabControl = UTabColorControl()
        tabControl.spacing = 0
        tabControl.itemWidth = 100
        tabControl.items = ["\(selfText)关注的", "关注\(selfText)的"]
        tabControl.selectedIndex = defaultIndex
        tabControl.renderActive()
        tabControl.setFont(Theme.font.text.withSize(16))
        tabControl.addTarget(self, action: #selector(self.handleChange), for: .valueChanged)
        
        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(Consts.height.statusBar)
            make.width.equalTo(200)
            make.height.equalTo(36)
        }
        
        tableView = UserFollowListTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.controller = self
        tableView.didFollow = { (data, bool) -> Promise<Void> in
            return MineService.followUser(uid: AuthServive.user!.id, id: data.user.id, follow: bool)
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }

    func loadData() {
        view.showLoadingView(cover: tableView)
        MineService.loadFollowList(uid: user.id).map{ result -> Void in
            self.dataSource = [result.from, result.to]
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
        if tabControl.selectedIndex < dataSource.count {
            tableView.data = dataSource[tabControl.selectedIndex]
            if tableView.data.isEmpty {
                view.showEmptyView()
            } else {
                view.hideErrorView()
            }
        }
    }
    
    @objc
    func handleChange() {
        renderView()
    }
}

