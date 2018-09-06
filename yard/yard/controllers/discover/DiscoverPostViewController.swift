//
//  DiscoverPostViewController.swift
//  yard
//
//  Created by wen on 2018/8/30.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostViewController: InputEditorViewController {

    var post: PostItem!
    var comments: [Comment] = [] {
        didSet {
            lineView.isHidden = comments.isEmpty
        }
    }
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    var pictureView: PictureView!
    var poetryView: DiscoverPostPoetryView!
    var actionView: DiscoverPostActionView!
    var likeListView: WikiLikeListView!
    var lineView: UIView!
    var shareButtonView: ShareButtonView?
    
    var tableView: TouchThroughTableView!
    var tableHeaderView: UIView!
    var tableHeaderHeight: CGFloat = 0
    
    let spacing: CGFloat = 16
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadComments()
    }
    
    func initView() {
        initNavigationBar()
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview().inset(Consts.height.tabBar)
        }
        tableView.tableFooterView = UIView()
        tableView.register(WikiCommentTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 64, bottom: 0, right: 16)
        tableView.separatorColor = Theme.color.grayBorder
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        tableView.tableHeaderView = tableHeaderView
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        tableHeaderView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        Shaper.setImage(imageView: avatarImageView, url: post.author.avatar)
        
        tableHeaderHeight += spacing + avatarImageView.frame.height
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(12)
            make.centerY.equalTo(avatarImageView)
        }
        nameLabel.font = Theme.font.text.withSize(14)
        nameLabel.textColor = Theme.textColor.darkGray
        nameLabel.text = post.author.username
        
        dateLabel = UILabel()
        tableHeaderView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(spacing)
            make.centerY.equalTo(nameLabel)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        dateLabel.text = Utils.getDateTextSinceNow(time: post.date)
        
        contentLabel = UILabel()
        tableHeaderView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(avatarImageView.snp.bottom).offset(post.content.isEmpty ? 0 : 12)
            if post.content.isEmpty {
                make.height.equalTo(0)
            }
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.black
        if !post.content.isEmpty {
            contentLabel.attributedText = NSAttributedString(string: post.content, attributes: DiscoverPostTableViewCell.getContentTextAttributes())
            tableHeaderHeight += 12 + post.content.height(width: view.frame.width - spacing * 2, attributes: DiscoverPostTableViewCell.getContentTextAttributes())
        }
        
        pictureView = PictureView(width: view.frame.width - spacing * 2, data: [])
        pictureView.render(data: post.images, thumbnail: post.images.count == 1 ? post.images : post.thumbnails)
        tableHeaderView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            if !post.images.isEmpty {
                make.top.equalTo(contentLabel.snp.bottom).offset(12)
                make.width.equalTo(pictureView.frame.width)
                make.height.equalTo(pictureView.frame.height)
            } else {
                make.top.equalTo(contentLabel.snp.bottom)
                make.width.equalTo(0)
                make.height.equalTo(0)
            }
        }
        pictureView.controller = self
        
        if !post.images.isEmpty {
            tableHeaderHeight += 12 + pictureView.frame.height
        }
        
        poetryView = DiscoverPostPoetryView(frame: CGRect(x: 0, y: 0, width: view.frame.width - spacing * 2, height: 0))
        poetryView.render(data: post.poetry)
        tableHeaderView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            if post.poetry != nil {
                make.top.equalTo(pictureView.snp.bottom).offset(12)
                make.height.equalTo(poetryView.frame.height)
            } else {
                make.top.equalTo(pictureView.snp.bottom)
                make.height.equalTo(0)
            }
        }
        poetryView.controller = self
        
        if post.poetry != nil {
            tableHeaderHeight += 12 + poetryView.frame.height
        }
        
        likeListView = WikiLikeListView(width: view.frame.width - 32, likes: post.likes)
        tableHeaderView.addSubview(likeListView)
        likeListView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            if !post.likes.isEmpty {
                make.top.equalTo(poetryView.snp.bottom).offset(8)
                make.height.equalTo(likeListView.height)
            } else {
                make.top.equalTo(poetryView.snp.bottom)
                make.height.equalTo(0)
            }
        }
        
        lineView = UIView()
        tableHeaderView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.grayBorder
        lineView.isHidden = true
        
        setHeaderHeight()
        
        let actionViewWrap = UIView()
        view.addSubview(actionViewWrap)
        actionViewWrap.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(Consts.height.tabBar)
        }
        Shaper.addTopShadowView(view: actionViewWrap)
        
        actionView = DiscoverPostActionView()
        actionViewWrap.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.trailing.equalToSuperview().inset(24)
            make.top.equalToSuperview()
            make.height.equalTo(44)
        }
        actionView.didSelected = actionDidSelected
        actionView.post = post
        actionView.likeCount = post.likes.count
        if let user = AuthServive.user {
            actionView.like = post.likes.contains { (item) -> Bool in
                return item.id == user.id
            }
        }
        
        initEditor(y: view.frame.height - Consts.height.tabBar)
    }
    
    func setHeaderHeight(animation: Bool = false) {
        var height = tableHeaderHeight
        if !post.likes.isEmpty {
            height += 8 + likeListView.height
        } else {
            height += 24
        }
        
        if animation {
            UIView.animate(withDuration: 0.4) {
                let header = self.tableView.tableHeaderView!
                header.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: height)
                self.tableView.tableHeaderView = header
            }
        } else {
            let header = tableView.tableHeaderView!
            header.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: height)
            tableView.tableHeaderView = header
        }
    }
    
    func poetryDidSelected(data: WikiPoetryContent?) {
        if let d = data {
            let controller = WikiPoetryDetailViewController()
            let poetry = WikiPoetrySummaryItem(
                id: d.id,
                title: d.title,
                description: d.description,
                author: d.author,
                dynasty: d.dynasty
            )
            controller.poetry = poetry
            navigationController?.pushViewController(controller, animated: true)
        }
    }
    
    func actionDidSelected(_ key: String, _ actionView: DiscoverPostActionView) {
        print(key)
        switch key {
        case "like":
            likePost(actionView)
            break
        case "comment":
            displayEditor()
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
        
        if actionView.like {
            post.likes.append(UserLite(id: user.id, username: user.username, avatar: user.avatar))
        } else {
            if let i = post.likes.firstIndex(where: { (u) -> Bool in
                u.id == user.id
            }) {
                post.likes.remove(at: i)
            }
        }
        
        likeListView.renderView(likes: post.likes)
        likeListView.snp.updateConstraints { (make) in
            if !post.likes.isEmpty {
                make.top.equalTo(poetryView.snp.bottom).offset(8)
                make.height.equalTo(likeListView.height)
            } else {
                make.top.equalTo(poetryView.snp.bottom)
                make.height.equalTo(0)
            }
        }
        
        setHeaderHeight(animation: true)
        
        _ = PostService.likePost(uid: user.id, id: actionView.post.id, like: actionView.like)
    }
    
    @objc override func keyboardWillHide(notification: NSNotification) {
        inputEditor.frame.origin.y = view.frame.height - actionView.frame.height - inputEditor.frame.height
    }
    
    override func inputDidSend(_ text: String) {
        if let user = AuthServive.user {
            PostService.commentPost(
                uid: user.id,
                id: post.id,
                content: text
                ).then{ comment -> Void in
                    self.inputEditor.textView.text = ""
                    self.displayToast(message: "发送成功")
                    self.updateComment(comment: comment)
                }.catch { (error) in
                    self.displayToast(message: "发送失败")
                }.always {
                    self.inputEditorMaskView.isHidden = true
            }
        }
    }
    
    func updateComment(comment: Comment) {
        comments.append(
            comment
        )
        actionView.commentCount = comments.count
        tableView.reloadData()
    }
    
    func loadComments() {
        PostService.loadComments(id: post.id, offset: comments.count).then{ result -> Void in
            self.comments += result
            self.tableView.reloadData()
        }
    }
}


extension DiscoverPostViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return comments.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCommentTableViewCell
        let comment = comments[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row == comments.count - 1 ? false : true
        cell.renderView(dataSource: comment)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let comment = comments[indexPath.row]
        let height = WikiCommentTableViewCell.getHeight(width: view.frame.width, dataSource: comment)
        
        return height
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}
