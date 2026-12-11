//
//  MineEditLocationViewController.swift
//  yard
//
//  Created by wen on 2018/9/21.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class MineEditLocationViewController: GroupSelectViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadData()
    }

    override func initView() {
        super.initView()
    }
    
    func loadData() {
        view.showLoadingView(cover: tableView)
        MineService.loadProvince().map{ result -> Void in
            self.tableView.data = result
            }.catch{ error in
                
            }.finally {
            self.view.hideLoadingView()
        }
    }
}
