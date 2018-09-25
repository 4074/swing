//
//  GroupSelectViewController.swift
//  yard
//
//  Created by wen on 2018/9/21.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class GroupSelectViewController: BaseViewController {

    var titles: [String] = []
    var dataSource: [LocationGroup] = []
    var tableView: GroupSelectTableView!
    var didSelect: (([LocationItem]) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !titles.isEmpty {
            title = titles.removeFirst()
        }
        initView()
    }

    func initView() {
        initNavigationBar()
        
        tableView = GroupSelectTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.controller = self
        tableView.data = dataSource
        tableView.titles = titles
        tableView.didSelect = didSelect
    }
}
