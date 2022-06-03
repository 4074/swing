//
//  UserViewController.swift
//  yard
//
//  Created by wen on 2018/9/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import IoniconsKit

class UserViewController: BaseViewController {

    var user: UserLite!
    var dataSource: UserIndicator!
    var posts: [PostItem] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    var poetry: [WikiPoetrySummaryItem] = []
    var favorite: [FavoriteItem] = []
    
    var moreButton: UIBarButtonItem!
    var tableView: UITableView!
    var tableHeaderView: UIView!
    
    var userTopView: UserTopView!
    
    var userView: UIView!
    var userBackgroundView: UIImageView!
    var userBlackView: UIView!
    
    var summaryView: UIView!
    var tabControl: UTabColorControl!
    var headerTabControl: UTabColorControl?
    var favoriteTableView: FavoriteListTableView!
    
    var avatarView: UIImageView!
    var nameLabel: UILabel!
    var signatureLabel: UILabel!
    var tagsView: TagsView!
    var chatButton: UIButton!
    var followButton: UIButton!
    var indicatorView: IndicatorView!
    var offsetYFit: CGFloat = Consts.height.navigationBar - 44
    
    var isSelf: Bool = false
    var modeIndex: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()

        isSelf = user.id == AuthServive.user?.id
        
        initView()
        loadData()
        loadPost()
    }
    
    func initView() {
        initNavigationBar()
        Shaper.setNavigationBarClear(navigationBar)
        backButton?.tintColor = Theme.color.white
        
        let userHeight: CGFloat = user.type == "publisher" ? 220 : 296
        let userTopHeight = userHeight + offsetYFit
        userTopView = UserTopView(frame: CGRect(x: 0, y: Consts.height.navigationBar - userTopHeight, width: view.frame.width, height: userTopHeight))
        view.addSubview(userTopView)
        userTopView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalTo(navigationBar)
            make.height.equalTo(userTopView.frame.height)
        }
        userTopView.isHidden = true
        
        let moreImage = UIImage.ionicon(with: .iosMore, textColor: UIColor.orange, size: CGSize(width: 30, height: 30))
        moreButton = UIBarButtonItem(image: moreImage, style: .plain, target: self, action: #selector(handleMore))
        moreButton.tintColor = Theme.color.white
//        navigationBar.topItem?.rightBarButtonItem = moreButton
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        tableView.backgroundColor = Theme.color.background
        tableView.register(PostTableViewCell.self, forCellReuseIdentifier: "Post")
        tableView.register(WikiPoetryTableViewCell.self, forCellReuseIdentifier: "Poetry")
        tableView.register(FavoriteListTableViewCell.self, forCellReuseIdentifier: "Favorite")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.tableFooterView = UIView()
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: userHeight))
        tableHeaderView.backgroundColor = Theme.color.content
        tableView.tableHeaderView = tableHeaderView
        
        userView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: userHeight))
        tableHeaderView.addSubview(userView)
        userView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(tableHeaderView.frame.height)
        }
        
        userBackgroundView = UIImageView(frame: CGRect(x: 0, y: -offsetYFit, width: view.frame.width, height: 308))
        userView.addSubview(userBackgroundView)
        userBackgroundView.contentMode = .scaleAspectFill
        userBackgroundView.layer.masksToBounds = true
        
        userBlackView = UIView(frame: userBackgroundView.frame)
        userView.addSubview(userBlackView)
        userBlackView.backgroundColor = .clear
        
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        userView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            if user.type == "publisher" {
                make.centerX.equalToSuperview()
            } else {
                make.leading.equalToSuperview().inset(16)
            }
            make.top.equalToSuperview().inset(60)
            make.width.equalTo(80)
            make.height.equalTo(80)
        }
        avatarView.setCornerRadius(40)
        avatarView.backgroundColor = Theme.color.background
        Shaper.setImage(imageView: avatarView, url: user.avatar)
        
        nameLabel = UILabel()
        userView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            if user.type == "publisher" {
                make.centerX.equalToSuperview()
            } else {
                make.leading.equalToSuperview().inset(16)
            }
            make.top.equalTo(avatarView.snp.bottom).offset(16)
        }
        nameLabel.setFont(Theme.font.medium.withSize(16))
        nameLabel.setTextColor(Theme.textColor.w1)
        nameLabel.text = user.username
        
        signatureLabel = UILabel()
        userView.addSubview(signatureLabel)
        signatureLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(nameLabel.snp.bottom).offset(8)
        }
        signatureLabel.setFont(Theme.font.text.withSize(12))
        signatureLabel.setTextColor(Theme.textColor.w1)
        
        tagsView = TagsView()
        userView.addSubview(tagsView)
        tagsView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(signatureLabel.snp.bottom).offset(8)
            make.width.equalTo(0)
            make.height.equalTo(0)
        }
        tagsView.hasBlur = true
        
        if !isSelf {
            followButton = UIButton()
            userView.addSubview(followButton)
            followButton.snp.makeConstraints { (make) in
                make.centerY.equalTo(avatarView)
                make.trailing.equalToSuperview().inset(16)
                make.width.equalTo(80)
                make.height.equalTo(32)
            }
            followButton.layer.cornerRadius = 16
            followButton.titleLabel?.font = Theme.font.text.withSize(14)
            followButton.addTarget(self, action: #selector(handleFollow), for: .touchUpInside)
            
            chatButton = UIButton()
            userView.addSubview(chatButton)
            chatButton.snp.makeConstraints { (make) in
                make.centerY.equalTo(followButton)
                make.trailing.equalTo(followButton.snp.leading).offset(-16)
                make.width.equalTo(32)
                make.height.equalTo(32)
            }
            chatButton.layer.cornerRadius = 16
            chatButton.layer.borderWidth = 1
            chatButton.layer.borderColor = Theme.color.white.withAlphaComponent(0.7).cgColor
            chatButton.setImage(UIImage.ionicon(with: Ionicons.iosChatbubbles, textColor: Theme.textColor.w1.withAlphaComponent(0.85), size: CGSize(width: 20, height: 20)), for: .normal)
            chatButton.addTarget(self, action: #selector(handleChat), for: .touchUpInside)
        }
        
        indicatorView = IndicatorView()
        userView.addSubview(indicatorView)
        indicatorView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(16)
            make.height.equalTo(indicatorView.frame.height)
        }
        indicatorView.textColors = (Theme.textColor.w1, Theme.textColor.w1)
        indicatorView.fonts = (Theme.font.text.withSize(12), Theme.font.text.withSize(16))
        
        tableHeaderView.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: userView.frame.height - 8)
        
        let selfText = AuthServive.getSelfText(id: user.id)
        tabControl = UTabColorControl()
        tabControl.frame = CGRect(x: 0, y: Consts.height.navigationBar, width: view.frame.width, height: 36)
        view.addSubview(tabControl)
        tabControl.backgroundColor = Theme.color.content
        tabControl.isHidden = true
        tabControl.spacing = 0
        tabControl.itemWidth = view.frame.width / 3
        tabControl.font = Theme.font.text.withSize(14)
        tabControl.items = ["最近阅读", "\(selfText)的动态", "\(selfText)的诗单"]
        tabControl.renderLine(color: Theme.color.separator.dark)
        tabControl.setFont(Theme.font.text.withSize(14))
        tabControl.addTarget(self, action: #selector(self.handleSummarySegmentedChange(sender:)), for: .valueChanged)
        
        if user.type == "publisher" {
            tabControl.frame = CGRect(x: tabControl.frame.minX, y: tabControl.frame.minY, width: tabControl.frame.width, height: 0)
            tabControl.isHidden = true
        }
        
        view.bringSubviewToFront(userTopView)
        view.bringSubviewToFront(navigationBar)
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView).offset(userView.frame.height + 12 + offsetYFit)
        }
        
        tableView.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.width.equalTo(view.frame.width)
            make.top.equalTo(tableView.tableHeaderView!.snp.bottom).offset(tabControl.frame.height + 20)
            make.height.equalTo(view.frame.height - tableView.tableHeaderView!.frame.height - tabControl.frame.height)
        }
    }
    
    var scrollY: CGFloat = 0

    @objc
    func handleSummarySegmentedChange(sender: UTabControl) {
        modeIndex = (sender == tabControl ? tabControl : headerTabControl!).selectedIndex
        let y = min(tableHeaderView.frame.height - Consts.height.navigationBar, scrollY)
        tableView.setContentOffset(CGPoint(x: 0, y: y), animated: false)
        handleDidScroll(y: y)

        if sender == self.tabControl {
            self.headerTabControl?.selectedIndex = self.modeIndex
            self.headerTabControl?.renderActive()
        } else {
            self.tabControl.selectedIndex = self.modeIndex
            self.tabControl.renderActive()
        }
        self.tableView.reloadData()

    }

    @objc
    func handleMore() {
        
    }
    
    func loadData() {
        if user.type == "publisher" {
            dataSource = UserIndicator(
                user: User(id: user.id, username: user.username, signature: "", avatar: user.avatar, cover: user.avatar, email: "", mobile: 0, role: 0, level: 0, sex: "", birthday: "", location: "", token: ""),
                level: 0,
                like: 0,
                follow: (from: 0, to: 0),
                followed: false,
                modify: (0, 0),
                history: [],
                favorite: []
            )
            renderView()
        } else {
            view.showLoadingView()
            MineService.loadUserIndicator(id: user.id).map{ result -> Void in
                self.dataSource = result
                self.renderView()
                }.catch{ error in
                    
                }.finally {
                    self.view.hideLoadingView()
            }
        }
    }
    
    func loadPost() {
        PostService.loadList(uid: user.id, reason: "load").map{ result -> Void in
            self.posts = result
            }.catch{ error in
                
            }.finally {
            
        }
    }

    func renderView() {
        if user.type == "publisher" {
            followButton.isHidden = true
            chatButton.isHidden = true
            indicatorView.isHidden = true
            tagsView.isHidden = true
        }
        
        let selfText = AuthServive.getSelfText(u: dataSource.user)
        
        Shaper.setImage(imageView: userBackgroundView, url: dataSource.user.cover, setNilBefore: false)
        signatureLabel.text = dataSource.user.signature
        tagsView.render(data: dataSource.user.getTags())
        tagsView.snp.updateConstraints { (make) in
            make.width.equalTo(tagsView.frame.width)
            make.height.equalTo(tagsView.frame.height)
        }
        indicatorView.render(data: [
            ("提交勘误", String(dataSource.modify.total), nil),
            ("收到的喜欢", String(dataSource.like), nil),
            ("\(selfText)的关注", String(dataSource.follow.from), goFollowList),
            ("关注\(selfText)的", String(dataSource.follow.to), goFollowList)
        ])
        
        tabControl.items = ["最近阅读", "\(selfText)的动态", "\(selfText)的诗单"]
        headerTabControl?.items = ["最近阅读", "\(selfText)的动态", "\(selfText)的诗单"]
         
        renderFollowButton()
        
        userTopView.render(user: dataSource.user)
        userBlackView.backgroundColor = Theme.color.black.withAlphaComponent(0.4)
        
        view.bringSubviewToFront(userTopView)
        view.bringSubviewToFront(navigationBar)
        
        var poetry = [WikiPoetrySummaryItem]()
        for item in dataSource.history {
            if let p = item.content as? WikiPoetrySummaryItem {
                poetry.append(p)
            }
        }
        self.poetry = poetry
        self.favorite = dataSource.favorite
        tableView.reloadData()
    }
    
    func goFollowList(index: Int) {
        let controller = MineFollowViewController()
        controller.user = dataSource.user
        controller.defaultIndex = index == 2 ? 1 : 0
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func renderFollowButton() {
        if isSelf { return }
        if !dataSource.followed {
            followButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.9)
            followButton.setTitleColor(Theme.textColor.w1, for: .normal)
            followButton.layer.borderWidth = 0
            followButton.setTitle(" 关注", for: .normal)
            followButton.setImage(UIImage.ionicon(with: Ionicons.mdAdd, textColor: Theme.textColor.w1, size: CGSize(width: 16, height: 16)), for: .normal)
        } else {
            followButton.backgroundColor = .clear
            followButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.85), for: .normal)
            followButton.layer.borderWidth = chatButton.layer.borderWidth
            followButton.layer.borderColor = chatButton.layer.borderColor
            followButton.setImage(nil, for: .normal)
            followButton.setTitle("已关注", for: .normal)
        }
    }
    
    func handleDidScroll(y: CGFloat) {
        
        scrollY = y
        print(y)
        if y <= -offsetYFit {
            userBackgroundView.frame = CGRect(x: 0, y: y, width: view.frame.width, height: userView.frame.height - y)
            userBlackView.frame = userBackgroundView.frame
        }
        
        if y >= userView.frame.height - Consts.height.navigationBar {
            if userTopView.isHidden {
                userTopView.isHidden = false
            }
        } else {
            if !userTopView.isHidden {
                userTopView.isHidden = true
            }
        }
        
        if user.type != "publisher" {
            if y > tableHeaderView.frame.height - Consts.height.navigationBar + 22 {
                if tabControl.isHidden {
                    tabControl.isHidden = false
                }
            } else {
                if !tabControl.isHidden {
                    tabControl.isHidden = true
                }
            }
        }
    }
    
    @objc
    func handleFollow() {
        if let user = AuthServive.user {
            let followResult = !dataSource.followed
            if followResult {
                follow(user: user, follow: followResult)
            } else {
                let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
                alert.view.tintColor = UIView().tintColor
                
                alert.addAction(UIAlertAction(title: "取消关注", style: .destructive, handler: { (_) in
                    self.follow(user: user, follow: followResult)
                }))
                
                alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        } else {
            Shaper.presentLoginViewIfNeed(controller: self)
        }
    }
    
    func follow(user: User, follow: Bool) {
        self.dataSource.followed = follow
        self.renderFollowButton()
        MineService.followUser(uid: user.id, id: dataSource.user.id, follow: follow).map{ _ -> Void in
        }.catch { error in
            self.dataSource.followed = !follow
            self.renderFollowButton()
            self.toast(error: error)
        }
    }
    
    @objc
    func handleChat() {
        if let sender =  AuthServive.user {
            var chat: Chat?
            for (_, c) in ChatService.chats {
                if c.partner.id == user.id {
                    chat = c
                    break
                }
            }
            if chat == nil {
                chat = Chat(id: ChatService.idIndex, partner: user, content: "", date: Utils.getTimestamp(), messages: [])
                ChatService.idIndex -= 1
            }
            
            let controller = ChatDetailViewController()
            controller.user = sender
            controller.chat = chat!
            navigationController?.pushViewController(controller, animated: true)
        } else {
            Shaper.presentLoginViewIfNeed(controller: self)
        }
    }
}

extension UserViewController {
    func goPostViewController(_ post: PostItem, _ isComment: Bool = false) {
        let controller = DiscoverPostViewController()
        controller.post = post
        controller.fromComment = isComment
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func poetryDidSelect(_ data: WikiPoetryContent?) {
        if let index = posts.firstIndex(where: { (item) -> Bool in
            return item.poetry?.id == data?.id
        }) {
            if let cell = tableView.cellForRow(at: IndexPath(row: index, section: 0)) {
                cell.setHighlighted(false, animated: true)
            }
        }
    }
    
    func actionDidSelect(_ key: String, _ actionView: PostActionView) {
        switch key {
        case "like":
            likePost(actionView)
            break
        case "comment":
            goPostViewController(actionView.post, true)
            break
        case "share":
            //            share()
            break
        default:
            break
        }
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
                posts[index].likes.append(UserLite(id: user.id, type: "user", username: user.username, avatar: user.avatar))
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

extension UserViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        var count = 0
        if modeIndex == 1 {
            count = posts.count
        } else if modeIndex == 0 {
            count = poetry.count
        } else {
            count = favorite.count
        }
        
        if count == 0 {
            tableView.showErrorViewMini(type: .empty)
        } else {
            tableView.hideErrorView()
        }
        
        return count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if modeIndex == 1 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Post", for: indexPath) as! PostTableViewCell
            let item = posts[indexPath.row]
            
            cell.render(data: item, controller: self)
            
            cell.pictureView.controller = self
            cell.poetryView.controller = self
            cell.poetryView.didSelected = poetryDidSelect
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            cell.actionView.didSelected = actionDidSelect
            
            return cell
        } else if modeIndex == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Poetry", for: indexPath) as! WikiPoetryTableViewCell
            let item = poetry[indexPath.row]
            cell.hasBottomSeparator = indexPath.row < poetry.count - 1
            cell.dataSource = item
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Favorite", for: indexPath) as! FavoriteListTableViewCell
            let item = favorite[indexPath.row]
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            cell.renderView(data: item)
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if modeIndex == 1 {
            goPostViewController(posts[indexPath.row])
        } else if modeIndex == 0 {
            let item = poetry[indexPath.row]
            let controller = WikiPoetryDetailViewController()
            controller.poetry = item
            navigationController?.pushViewController(controller, animated: true)
        } else {
            let item = favorite[indexPath.row]
            let controller = FavoriteDetailViewController()
            controller.favorite = item
            navigationController?.pushViewController(controller, animated: true)
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if user.type == "publisher" {
            return nil
        }
        
        let tabControl = UTabColorControl()
        tabControl.spacing = self.tabControl.spacing
        tabControl.itemWidth = self.tabControl.itemWidth
        tabControl.font = self.tabControl.font
        tabControl.items = self.tabControl.items
        tabControl.frame = self.tabControl.bounds
        tabControl.backgroundColor = self.tabControl.backgroundColor
        
        tabControl.renderLine(color: Theme.color.separator.dark)
        tabControl.addTarget(self, action: #selector(self.handleSummarySegmentedChange(sender:)), for: .valueChanged)
        tabControl.selectedIndex = modeIndex
        tabControl.renderActive()
        
        headerTabControl = tabControl
        
        return tabControl
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return user.type == "publisher" ? 0 : 36
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        handleDidScroll(y: scrollView.contentOffset.y)
    }
    
}
