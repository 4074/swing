//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import Refresher

class DiscoverViewController: BaseViewController, UIGestureRecognizerDelegate {
    
    var addButton: UIBarButtonItem!
    var tableView: PostTableView!
    var collectionView: DiscoverApplicationCollectionView!
    var apps = [DiscoverApplication]()
    var posts = [PostItem]() {
        didSet {
            tableView.posts = posts
            tableView.reloadData()
        }
    }
    var postLoading: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
        loadPost()
        listen()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !postLoading && posts.isEmpty {
            loadPost()
        }
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleRemove), name: NotificationName.post.remove, object: nil)
    }
    
    @objc
    func handleRemove(_ sender: Notification) {
        if let id = sender.object as? Int {
            posts = posts.filter({ (item) -> Bool in
                return item.id != id
            })
        }
    }
    
    func initView() {
        initNavigationBar(title: "发现", withBack: false)
        let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
        addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        apps = [
            DiscoverApplication(key: "head", name: "藏头诗", tag: "beta"),
            DiscoverApplication(key: "pickup", name: "诗词消消看", tag: ""),
//            DiscoverApplication(key: "exam", name: "诗词大会", tag: "")
        ]
        
        tableView = PostTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.controller = self
        
        let tableHeaderView = UIView()
        collectionView = DiscoverApplicationCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 60))
        tableHeaderView.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(collectionView.frame.height)
        }
        collectionView.data = apps
        collectionView.didSelected = goNext
        
        tableHeaderView.frame = CGRect(x: 0, y: 12, width: view.frame.width, height: collectionView.frame.height + 32)
        tableHeaderView.backgroundColor = Theme.color.white
        
        let tableHeaderWrap = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderView.frame.height + 24))
        tableHeaderWrap.addSubview(tableHeaderView)
        
        tableView.tableHeaderView = tableHeaderWrap
        
        tableView.addPullToRefreshWithAction({
            self.loadPost()
        }, withAnimator: RefreshAnimator(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 60)))
    }
    
    func loadPost() {
        postLoading = true
        PostService.loadList().then{ result -> Void in
            self.postLoading = false
            self.tableView.stopPullToRefresh()
            self.posts = result
        }.catch{ error in
            self.postLoading = false
            self.tableView.stopPullToRefresh()
        }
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
        controller.didCreate = handleDidCreate
        present(controller, animated: true, completion: nil)
    }
    
    func handleDidCreate(_ post: PostItem) {
        posts.insert(post, at: 0)
        tableView.reloadData()
    }
}
