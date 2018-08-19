//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverViewController: BaseViewController, UIGestureRecognizerDelegate {
    
    var addButton: UIBarButtonItem!
    var tableView: UITableView!
    var collectionView: DiscoverApplicationCollectionView!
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
        initNavigationBar(title: "发现", withBack: false)
        let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
        addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        dataSource = [
            DiscoverApplication(key: "head", name: "藏头诗"),
            DiscoverApplication(key: "pickup", name: "诗词消消看"),
            DiscoverApplication(key: "exam", name: "诗词大会")
        ]
        
        tableView = UITableView()
        tableView.backgroundColor = Theme.color.grayBackground
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        
        let tableHeaderView = UIView()
        collectionView = DiscoverApplicationCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 60))
        tableHeaderView.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(collectionView.frame.height)
        }
        collectionView.data = dataSource
        collectionView.didSelected = goNext
        
        tableHeaderView.frame = CGRect(x: 0, y: 12, width: view.frame.width, height: collectionView.frame.height + 32)
        tableHeaderView.backgroundColor = Theme.color.white
        
        let tableHeaderWrap = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderView.frame.height + 24))
        tableHeaderWrap.addSubview(tableHeaderView)
        
        tableView.tableHeaderView = tableHeaderWrap
        
    }
    
    func goNext(_ app: DiscoverApplication) {
        switch app.key {
        case "head":
            let controller = DiscoverHeadPoetryViewController()
            controller.application = app
            navigationController?.pushViewController(controller, animated: true)
        case "pickup":
            let controller = DiscoverPickupListViewController()
            navigationController?.pushViewController(controller, animated: true)
        default:
            return
        }
    }
    
    @objc
    func create() {
        let controller = EditorViewController()
        present(controller, animated: true, completion: nil)
    }
}

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 12
    }
}





