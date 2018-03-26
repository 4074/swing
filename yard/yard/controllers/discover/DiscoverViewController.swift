//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverViewController: UIViewController, UIGestureRecognizerDelegate {
    
    var navigationBar: UINavigationBar!
    var tableView: UITableView!
    var dataSource = [DiscoverApplication]()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "发现")
        
        dataSource.append(
            DiscoverApplication(name: "藏头诗")
        )
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.dataSource = self
        tableView.delegate = self
    }
}

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        let app = dataSource[indexPath.row]
        cell.textLabel?.text = app.name
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let controller = DiscoverHeadPoetryViewController()
        let app = dataSource[indexPath.row]
        controller.application = app
        navigationController?.pushViewController(controller, animated: true)
    }
}





