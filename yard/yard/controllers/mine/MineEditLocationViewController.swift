//
//  MineEditLocationViewController.swift
//  yard
//
//  Created by wen on 2018/9/21.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class MineEditLocationViewController: GroupSelectViewController {

    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadData()
    }

    override func initView() {
        super.initView()
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView)
        }
    }
    
    func loadData() {
        view.toggleSpinView(spinView, visible: true)
        MineService.loadProvince().then{ result -> Void in
            self.tableView.data = result
            }.always {
            self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
}
