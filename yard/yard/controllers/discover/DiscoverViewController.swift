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
    var tableView: UITableView!
    var collectionView: DiscoverApplicationCollectionView!
    var apps = [DiscoverApplication]()
    var posts = [PostItem]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
        loadPost()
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
        
        apps = [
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
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableViewAutomaticDimension
        tableView.estimatedRowHeight = 200
        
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
        tableView.separatorStyle = .none
        tableView.register(DiscoverPostTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        tableView.addPullToRefreshWithAction({
            self.loadPost()
        }, withAnimator: RefreshAnimator(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 60)))
    }
    
    func loadPost() {
        PostService.loadList().then{ result -> Void in
            self.posts = result
            self.tableView.stopPullToRefresh()
            self.tableView.reloadData()
        }.catch{ error in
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
    
    func goPostView(post: PostItem, isComment: Bool = false) {
        let controller = DiscoverPostViewController()
        controller.post = post
        controller.fromComment = isComment
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func poetryDidSelected(data: WikiPoetryContent?) {
        if let index = posts.firstIndex(where: { (item) -> Bool in
            return item.poetry?.id == data?.id
        }) {
            if let cell = tableView.cellForRow(at: IndexPath(row: index, section: 0)) {
                cell.setHighlighted(false, animated: true)
            }
        }
    }
    
    func actionDidSelected(_ key: String, _ actionView: DiscoverPostActionView) {
        print(key)
        switch key {
        case "like":
            likePost(actionView)
            break
        case "comment":
            goPostView(post: actionView.post, isComment: true)
            break
        case "share":
            //            share()
            break
        default:
            break
        }
    }
    
    func likePost(_ actionView: DiscoverPostActionView) {
        guard let user = AuthServive.user else {
            LoginViewController.present()
            return
        }
        UIImpactFeedbackGenerator().impactOccurred()
        actionView.like = !actionView.like
        actionView.likeCount += actionView.like ? 1 : -1
        
        if let index = posts.firstIndex(where: { (item) -> Bool in
            return item.id == actionView.post.id
        }) {
            if actionView.like {
                posts[index].likes.append(UserLite(id: user.id, username: user.username, avatar: user.avatar))
            } else {
                if let i = posts[index].likes.firstIndex(where: { (u) -> Bool in
                    u.id == user.id
                }) {
                    posts[index].likes.remove(at: i)
                }
            }
        }
        
        _ = PostService.likePost(uid: user.id, id: actionView.post.id, like: actionView.like)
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

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return posts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! DiscoverPostTableViewCell
        let item = posts[indexPath.row]
        
        cell.render(data: item, controller: self)
        
        cell.pictureView.controller = self
        cell.poetryView.controller = self
        cell.poetryView.didSelected = poetryDidSelected
        
        cell.actionView.didSelected = actionDidSelected
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = posts[indexPath.row]
        goPostView(post: item)
    }
    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        let cell = tableView.cellForRow(at: indexPath) as! DiscoverPostTableViewCell
//        print(cell.dataSource)
//        return DiscoverPostTableViewCell.computeHeight(width: view.frame.width, data: posts[indexPath.row])
//    }
}

