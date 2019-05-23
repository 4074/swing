//
//  UserListViewController.swift
//  yard
//
//  Created by wen on 2018/10/3.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class UserListViewController: BaseViewController {

    var user: User!
    var users: [UserLite] = []
    var dataSource: [UserForFollow] = []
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
//        addNavigationBarShadow()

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
        
//        view.bringSubview(toFront: navigationMockView)
        view.bringSubviewToFront(navigationBar)
    }
    
    func loadData() {
        view.showLoadingView(cover: tableView)
        MineService.loadFollowList(uid: user.id, users: users).map{ result -> Void in
            self.dataSource = result.from
            self.renderView()
            }.catch{error in
                
            }.finally {
                self.view.hideLoadingView()
        }
    }
    
    func renderView() {
        tableView.data = dataSource
    }
}
