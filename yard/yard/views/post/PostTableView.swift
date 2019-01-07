//
//  PostTableView.swift
//  yard
//
//  Created by wen on 2018/9/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class PostTableView: UITableView {

    var posts: [PostItem] = []
    
    var controller: UIViewController?
    var didScroll: ((UIScrollView) -> Void)?
    
    override init(frame: CGRect, style: UITableViewStyle) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.background
        tableFooterView = UIView()
        
        rowHeight = UITableViewAutomaticDimension
        estimatedRowHeight = 200
        separatorStyle = .none
        
        register(PostTableViewCell.self, forCellReuseIdentifier: "Cell")
        dataSource = self
        delegate = self
    }
    
    func goPostViewController(_ post: PostItem, _ isComment: Bool = false) {
        let controller = DiscoverPostViewController()
        controller.post = post
        controller.fromComment = isComment
        self.controller?.navigationController?.pushViewController(controller, animated: true)
    }
    
    func poetryDidSelect(_ data: WikiPoetryContent?) {
        if let index = posts.firstIndex(where: { (item) -> Bool in
            return item.poetry?.id == data?.id
        }) {
            if let cell = cellForRow(at: IndexPath(row: index, section: 0)) {
                cell.setHighlighted(false, animated: true)
            }
        }
    }
    
    func actionDidSelect(_ key: String, _ actionView: PostActionView) {
        print(key)
        switch key {
        case "like":
            likePost(actionView)
            break
        case "comment":
            goPostViewController(actionView.post, true)
            break
        case "share":
            sharePost(actionView.post)
            break
        default:
            break
        }
    }
    
    func sharePost(_ post: PostItem) {
        let next = SharePostViewController()
        next.post = post
        controller?.navigationController?.pushViewController(next, animated: true)
    }
    
    func likePost(_ actionView: PostActionView) {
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
}

extension PostTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return posts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! PostTableViewCell
        let item = posts[indexPath.row]
        
        cell.render(data: item, controller: controller)
        
        cell.pictureView.controller = controller
        cell.poetryView.controller = controller
        cell.poetryView.didSelected = poetryDidSelect
        
        cell.actionView.didSelected = actionDidSelect
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        goPostViewController(posts[indexPath.row])
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        didScroll?(scrollView)
    }
}
