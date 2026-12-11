//
//  DiscoverPostViewController.swift
//  yard
//
//  Created by wen on 2018/8/30.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import SafariServices

class DiscoverPostViewController: InputEditorViewController {

    var id: Int?
    var post: PostItem!
    var comments: [Comment] = [] {
        didSet {
            if comments.isEmpty {
                tableView.showEmptyLabel(text: "还没有评论～")
            } else {
                tableView.hideEmptyLabel()
                if let f = tableView.tableFooterView {
                    tableView.tableFooterView?.frame = CGRect(x: f.frame.minX, y: f.frame.minY, width: f.frame.width, height: 44)
                }
            }
        }
    }
    var selectedComment: Comment?
    var replyUser: UserLite?
    
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var dateLabel: UILabel!
    var linkButton: UIButton!
    var contentLabel: UILabel!
    var fromComment: Bool = false
    
    var pictureView: PictureView!
    var poetryView: PostPoetryView!
    var actionView: PostActionView!
    var actionShadowView: UIView?
    var likeListView: WikiLikeListView!
    var lineView: UIView!
    
    var tableView: TouchThroughTableView!
    var tableHeaderView: UIView!
    var tableFooterView: TableLoadingFooterView!
    var tableHeaderHeight: CGFloat = 0
    
    let spacing: CGFloat = 16
    
    var lastId: Int = 0
    var hasMore: Bool = false
    var moreThanOnePage: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadPost()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if id != nil {
            displayEditorIfNeed()
        }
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
        tableView.register(WikiCommentTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 64, bottom: 0, right: 16)
        Shaper.setTableView(tableView)
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        tableView.tableHeaderView = tableHeaderView
        
        tableFooterView = TableLoadingFooterView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 88))
        tableView.tableFooterView = tableFooterView
        tableView.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalTo(view)
            make.trailing.equalTo(view)
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(view).inset(Consts.height.tabBar)
        }

    }
    
    func loadPost() {
        if let id = self.id {
            tableView.showLoadingView()
            PostService.loadDetail(id: id).map{ result -> Void in
                self.post = result
                self.renderPost()
                self.addViewCount()
                self.loadComments()
                }.catch { (error) in
                    self.toast(error: error)
                }.finally {
                    self.tableView.hideLoadingView()
            }
        } else {
            renderPost()
            addViewCount()
            loadComments()
        }
    }
    
    func addViewCount() {
        var uid: Int = -1
        if let user = AuthServive.user {
            uid = user.id
        }
        _ = PostService.viewPost(id: post.id, uid: uid)
    }
    
    func renderPost() {
        if post.author.id == AuthServive.user?.id {
            Shaper.addMoreButton(navigationBar, action: #selector(handleMore))
        }
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        tableHeaderView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.controller = self
        avatarView.render(data: post.author)
        
        tableHeaderHeight += spacing + avatarView.frame.height
        
        nameButton = NameButton()
        tableHeaderView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.centerY.equalTo(avatarView)
        }
        nameButton.controller = self
        nameButton.render(data: post.author)
        
        dateLabel = UILabel()
        tableHeaderView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(spacing)
            if post.author.type == "publisher" {
                make.top.equalTo(nameButton)
            } else {
                make.centerY.equalTo(nameButton)
            }
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.b2
        dateLabel.text = Utils.getDateTextSinceNow(time: post.date)
        
        linkButton = UIButton()
        tableHeaderView.addSubview(linkButton)
        linkButton.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(spacing)
            make.bottom.equalTo(nameButton).offset(4)
            make.height.equalTo(20)
        }
        linkButton.titleLabel?.font = UIFont.ionicon(of: 12)
        linkButton.setTitleColor(Theme.textColor.link, for: .normal)
        linkButton.setTitle(String.ionicon(with: .iosLink) + " 原文", for: .normal)
        linkButton.isHidden = post.author.type != "publisher"
        linkButton.addTarget(self, action: #selector(handleLink), for: .touchUpInside)
        
        contentLabel = UILabel()
        tableHeaderView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.width.equalTo(view.frame.width - spacing * 2)
            make.top.equalTo(avatarView.snp.bottom).offset(post.content.isEmpty ? 0 : 12)
            if post.content.isEmpty {
                make.height.equalTo(0)
            }
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.b1
        contentLabel.numberOfLines = 0
        if !post.content.isEmpty {
            contentLabel.attributedText = NSAttributedString(string: post.content, attributes: PostTableViewCell.getContentTextAttributes())
            tableHeaderHeight += 12 + post.content.height(width: view.frame.width - spacing * 2, attributes: PostTableViewCell.getContentTextAttributes())
        }
        
        pictureView = PictureView(width: view.frame.width - spacing * 2, data: [])
        pictureView.render(data: post.images, thumbnail: post.images.count == 1 ? post.images : post.thumbnails, size: post.imageSizes)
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
        
        poetryView = PostPoetryView(frame: CGRect(x: 0, y: 0, width: view.frame.width - spacing * 2, height: 0))
        poetryView.render(data: post.poetry)
        tableHeaderView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.width.equalTo(poetryView.frame.width)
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
        likeListView.controller = self
        tableHeaderView.addSubview(likeListView)
        likeListView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.width.equalTo(view.frame.width - spacing * 2)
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
            make.width.equalTo(view.frame.width - spacing * 2)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.separator.dark
        
        setHeaderHeight()
        
        let actionViewWrap = UIView()
        view.addSubview(actionViewWrap)
        actionViewWrap.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(Consts.height.tabBar)
        }
        actionShadowView = Shaper.addTopShadowView(view: actionViewWrap)
        
        actionView = PostActionView()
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
        displayEditorIfNeed()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
            actionShadowView?.layer.shadowColor = Theme.color.shadow.cgColor
        }
    }
    
    func displayEditorIfNeed() {
        if fromComment {
            fromComment = false
            self.actionDidSelected("comment", self.actionView)
        }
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
    
    @objc
    func handleLink() {
        if !post.link.isEmpty, let url = URL(string: post.link) {
            let config = SFSafariViewController.Configuration()
            config.entersReaderIfAvailable = false
            let controller = SFSafariViewController(url: url, configuration: config)
            present(controller, animated: true, completion: nil)
        } else {
            toast(message: "无法跳转到原文", type: .error)
        }
    }
    
    @objc
    func handleMore() {
        Utils.alert(controller: self, sure: [("删除动态", {
            Utils.alert("确定删除动态吗？", message: nil, controller: self, sure: {
                self.delete()
            }, cancel: {}, text: ("删除", "取消"))
        })])
    }
    
    func delete() {
        tableView.showLoadingView()
        PostService.removePost(uid: post.author.id, id: post.id).map{ _ -> Void in
            self.tableView.hideLoadingView()
            NotificationCenter.default.post(name: NotificationName.post.remove, object: self.post.id)
            self.goBack()
        }.catch { (error) in
            self.tableView.hideLoadingView()
            self.toast(error: error)
        }
    }
    
    func actionDidSelected(_ key: String, _ actionView: PostActionView) {
        if key == "share" || Shaper.presentLoginViewIfNeed(controller: self) {
            switch key {
            case "like":
                likePost(actionView)
            case "comment":
                inputEditor.setPlaceholder()
                displayEditor()
            case "share":
                sharePost()
            default:
                break
            }
        }
    }
    
    func sharePost() {
        let next = SharePostViewController()
        next.modalPresentationStyle = .overFullScreen
        next.post = post
        present(next, animated: true, completion: nil)
    }
    
    func replyDidSelected(_ comment: Comment, _ reply: CommentReply, _ type: CommentReplyLabelSelectType) {
        if type == .other {
            selectedComment = comment
            replyUser = comment.author
            inputEditor.setPlaceholder(text: "回复\(comment.author.username)")
            displayEditor()
        } else if type == .author {
            MainService.pushUserViewController(navigation: navigationController, user: reply.author)
        } else if type == .reply {
            if let r = reply.reply {
                MainService.pushUserViewController(navigation: navigationController, user: r)
            }
        }
    }
    
    func contentDidSelected(_ comment: Comment) {
        selectedComment = comment
        replyUser = nil
        inputEditor.setPlaceholder(text: "回复评论")
        displayEditor()
    }
    
    func likePost(_ actionView: PostActionView) {
        guard let user = AuthServive.user else {
            return
        }
        UIImpactFeedbackGenerator().impactOccurred()
        actionView.like = !actionView.like
        actionView.likeCount += actionView.like ? 1 : -1
        
        if actionView.like {
            post.likes.append(UserLite(id: user.id, type: "user", username: user.username, avatar: user.avatar))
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
        
        PostService.likePost(
            uid: user.id, id: actionView.post.id, like: actionView.like
            ).map { bool -> Void in
                NotificationCenter.default.post(name: NotificationName.post.like, object: (id: self.post.id, likes: self.post.likes))
            }.catch { (error) in
                self.toast(error: error)
            }.finally {
        }
    }
    
    @objc override func handleKeyboardWillHide(notification: NSNotification) {
        selectedComment = nil
        replyUser = nil
        inputEditor.frame.origin.y = view.frame.height - actionView.frame.height - inputEditor.frame.height
    }
    
    override func inputDidSend(_ text: String) {
        if let user = AuthServive.user {
            PostService.commentPost(
                uid: user.id,
                rid: String(post.id),
                content: text,
                cid: selectedComment?.id ?? 0,
                reply: replyUser?.id ?? 0
                ).map{ comment -> Void in
                    self.inputEditor.textView.text = ""
                    self.toast(message: "发送成功")
                    self.updateComment(comment: comment)
                }.catch { (error) in
                    self.toast(error: error)
                }.finally {
                    self.inputEditorMaskView.isHidden = true
            }
        }
    }
    
    func updateComment(comment: Comment) {
        if let index = comments.firstIndex(where: { (item) -> Bool in
            return item.id == comment.id
        }) {
            comments[index] = comment
        } else {
            comments.insert(comment, at: 0)
            post.comments.append(comment)
            actionView.commentCount = post.comments.count
        }
        tableView.reloadData()
    }
    
    func loadComments(offset: Int = 0) {
        if offset == 0 {
            moreThanOnePage = false
            tableFooterView.setStatus(.loading)
        }
        PostService.loadComments(id: post.id, lastId: lastId).map{ result -> Void in
            self.lastId = result.lastId
            self.hasMore = result.hasMore
            if offset != 0 {
                self.comments += result.comments
            } else {
                self.moreThanOnePage = result.hasMore
                self.comments = result.comments
            }
            self.tableView.reloadData()
            }.catch{ error in
                
            }.finally {
            if offset == 0 {
                self.tableFooterView.setStatus(.hidden)
            }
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
        cell.didContentSelect = contentDidSelected
        cell.didReplySelect = replyDidSelected
        cell.renderView(dataSource: comment, controller: self)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let comment = comments[indexPath.row]
        let height = WikiCommentTableViewCell.getHeight(width: view.frame.width, dataSource: comment)
        
        return height
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let comment = comments[indexPath.row]
        
        let controller = CommentViewController()
        controller.comment = comment
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if moreThanOnePage && indexPath.row == comments.count - 1 {
            if !hasMore {
                tableFooterView.setStatus(.noMore)
            } else {
                tableFooterView.setStatus(.loading)
                loadComments(offset: comments.count)
            }
        }
    }
}
