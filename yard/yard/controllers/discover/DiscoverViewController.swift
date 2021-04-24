//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import URefresher
import PromiseKit

enum LoadReason: String {
    case load = "load"
    case more = "more"
    case refresh = "refresh"
}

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
    var loadReason: LoadReason = .load
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
        loadPost()
        listen()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        if !postLoading && posts.isEmpty {
//            loadPost()
//        }
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleRemove), name: NotificationName.post.remove, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleLike), name: NotificationName.post.like, object: nil)
    }
    
    @objc
    func handleRemove(_ sender: Notification) {
        if let id = sender.object as? Int {
            posts = posts.filter({ (item) -> Bool in
                return item.id != id
            })
        }
    }
    
    @objc
    func handleLike(_ sender: Notification) {
        if let data = sender.object as? (id: Int, likes: [UserLite]) {
            if let index = posts.firstIndex(where: { (item) -> Bool in
                item.id == data.id
            }) {
                posts[index].likes = data.likes
            }
        }
    }
    
    func initView() {
        initNavigationBar(title: "发现", withBack: false)
        let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
        addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.b2
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        apps = [
            DiscoverApplication(key: "head", name: "藏头诗", tag: "beta"),
            DiscoverApplication(key: "pickup", name: "诗词消消看", tag: ""),
//            DiscoverApplication(key: "exam", name: "诗词大会", tag: "")
        ]
        
        tableView = PostTableView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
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
        tableHeaderView.backgroundColor = Theme.color.content
        
        let tableHeaderWrap = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderView.frame.height + 24))
        tableHeaderWrap.addSubview(tableHeaderView)
        
        tableView.tableHeaderView = tableHeaderWrap
        tableView.didLoadMore = handleLoadMore
        
        let animator = URefresherArticleAnimator(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 48))
        animator.barColor = Theme.color.tint
        animator.render()
//        tableView.addURefresher({
//            self.loadPost()
//        }, animator: animator)
        tableView.addURefresher(launcher: { () -> (Any) in
            self.loadReason = .refresh
            return self.loadPostPromise(beforeDate: self.posts.last?.date)
        }, recycler: { (promise) in
            if let promise = promise as? Promise<[PostItem]> {
                self.handlePostPromise(promise: promise)
            }
        }, animator: animator)
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(tableHeaderWrap.frame.height)
            make.bottom.equalToSuperview()
        }
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(tableHeaderWrap.frame.height)
            make.bottom.equalToSuperview()
        }
    }
    
    func loadPost(beforeDate: Int? = nil, afterDate: Int? = nil) {
        if loadReason == .load {
            view.showLoadingView()
        }
        handlePostPromise(promise: loadPostPromise(beforeDate: beforeDate, afterDate: afterDate))
    }
    
    func loadPostPromise(beforeDate: Int? = nil, afterDate: Int? = nil) -> Promise<[PostItem]> {
        postLoading = true
        return PostService.loadList(uid: nil, reason: loadReason.rawValue, beforeDate: beforeDate, afterDate: afterDate)
    }
    
    func handlePostPromise(promise: Promise<[PostItem]>) {
        promise.map{ result -> Void in
            if self.loadReason == .load {
                self.tableView.hasMore = true
                self.posts = result
            } else if self.loadReason == .more {
                if result.isEmpty {
                    self.tableView.hasMore = false
                } else {
                    self.tableView.footerView.status = .normal
                }
                self.posts += result
            } else if self.loadReason == .refresh {
                self.posts = result
            }
            
            
            }.catch{ error in
                if self.posts.isEmpty {
                    self.view.showErrorView(error: error, retry: {
                        self.loadPost()
                    })
                } else {
                    self.toast(error: error)
                }
            }.finally {
                self.postLoading = false
                self.tableView.stopURefresher()
                self.view.hideLoadingView()
        }
    }
    
    func handleLoadMore() {
        loadReason = .more
        loadPost(beforeDate: nil, afterDate: posts.last?.date)
    }
    
    func goNext(_ app: DiscoverApplication) {
        switch app.key {
        case "head":
            let controller = DiscoverHeadPoetryViewController()
            controller.application = app
            navigationController?.pushViewController(controller, animated: true)
        case "pickup":
            let controller = DiscoverPickupListViewController()
            controller.title = app.name
            navigationController?.pushViewController(controller, animated: true)
        default:
            return
        }
    }
    
    @objc
    func create() {
        if let _ = AuthServive.user {
            let controller = EditorViewController()
            controller.didCreate = handleDidCreate
            present(controller, animated: true, completion: nil)
        } else {
            let controller = LoginViewController()
            controller.didDisappear = { b in
                if b {
                    self.create()
                }
            }
            LoginViewController.present(parent: self, controller: controller)
        }
    }
    
    func handleDidCreate(_ post: PostItem) {
        tableView.setContentOffset(.zero, animated: true)
        Utils.setTimeout(0.6) {
            self.posts.insert(post, at: 0)
            self.tableView.reloadData()
        }
    }
}
