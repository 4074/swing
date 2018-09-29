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
    
    var moreButton: UIBarButtonItem!
    var tableView: UITableView!
    var tableHeaderView: UIView!
    
    var userView: UIView!
    var userBackgroundView: UIImageView!
    var userBlackView: UIView!
    
    var summaryView: UIView!
    var tabControl: UTabColorControl!
    var poetryTableView: WikiPoetryTableView!
    var favoriteTableView: FavoriteListTableView!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var avatarView: UIImageView!
    var nameLabel: UILabel!
    var signatureLabel: UILabel!
    var tagsView: TagsView!
    var chatButton: UIButton!
    var followButton: UIButton!
    var indicatorView: IndicatorView!
    var offsetYFit: CGFloat = Consts.height.navigationBar - 44
    
    var isSelf: Bool = false
    var modeIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()

        isSelf = user.id == AuthServive.user?.id
        
        initView()
        loadData()
        loadPost()
    }
    
    func initView() {
        initNavigationBar()
        navigationBar.tintColor = .clear
        navigationBar.barTintColor = .clear
        backButton?.tintColor = Theme.color.white
        navigationBar.isTranslucent = true
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.shadowImage = UIImage()
        
        let moreImage = UIImage.ionicon(with: .iosMore, textColor: UIColor.orange, size: CGSize(width: 30, height: 30))
        moreButton = UIBarButtonItem(image: moreImage, style: .plain, target: self, action: #selector(handleMore))
        moreButton.tintColor = Theme.color.white
        navigationBar.topItem?.rightBarButtonItem = moreButton
        
        tableView = PostTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        tableView.register(PostTableViewCell.self, forCellReuseIdentifier: "Post")
        tableView.register(WikiPoetryTableViewCell.self, forCellReuseIdentifier: "Poetry")
        tableView.dataSource = self
        tableView.delegate = self
//        tableView.didScroll = handleDidScroll
//        tableView.controller = self
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 296))
        tableView.tableHeaderView = tableHeaderView
        
        userView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 296))
        tableHeaderView.addSubview(userView)
        userView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(userView.frame.height)
        }
        
        userBackgroundView = UIImageView(frame: CGRect(x: 0, y: -offsetYFit, width: view.frame.width, height: 308))
        userView.addSubview(userBackgroundView)
        userBackgroundView.contentMode = .scaleAspectFill
        userBackgroundView.layer.masksToBounds = true
        
        userBlackView = UIView(frame: userBackgroundView.frame)
        userView.addSubview(userBlackView)
        userBlackView.backgroundColor = Theme.color.black.withAlphaComponent(0.3)
        
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        userView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(60)
            make.width.equalTo(80)
            make.height.equalTo(80)
        }
        avatarView.setCornerRadius(40)
        avatarView.backgroundColor = Theme.color.grayBackground
        Shaper.setImage(imageView: avatarView, url: user.avatar)
        
        nameLabel = UILabel()
        userView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(avatarView.snp.bottom).offset(16)
        }
        nameLabel.setFont(Theme.font.text.withSize(16))
        nameLabel.setTextColor(Theme.textColor.white)
        nameLabel.text = user.username
        
        signatureLabel = UILabel()
        userView.addSubview(signatureLabel)
        signatureLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(nameLabel.snp.bottom).offset(8)
        }
        signatureLabel.setFont(Theme.font.text.withSize(12))
        signatureLabel.setTextColor(Theme.textColor.white)
        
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
            chatButton.setImage(UIImage.ionicon(with: Ionicons.iosChatbubbles, textColor: Theme.textColor.white.withAlphaComponent(0.85), size: CGSize(width: 20, height: 20)), for: .normal)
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
        indicatorView.textColors = (Theme.textColor.white, Theme.textColor.white)
        indicatorView.fonts = (Theme.font.text.withSize(12), Theme.font.text.withSize(16))
        
        summaryView = UIView(frame: CGRect(x: 0, y: userView.frame.height + 12, width: view.frame.width, height: 36))
        tableHeaderView.addSubview(summaryView)
        summaryView.backgroundColor = Theme.color.white
        summaryView.clipsToBounds = true
        
        tabControl = UTabColorControl()
        tabControl.spacing = 0
        tabControl.itemWidth = view.frame.width / 3
        tabControl.items = ["他的动态", "最近阅读", "他的诗单"]
        summaryView.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(36)
        }
        tabControl.renderLine(color: Theme.color.darkBorder)
        tabControl.setFont(Theme.font.text.withSize(14))
        tabControl.addTarget(self, action: #selector(self.handleSummarySegmentedChange), for: .valueChanged)
        
        poetryTableView = WikiPoetryTableView()
        summaryView.addSubview(poetryTableView)
        poetryTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        poetryTableView.isScrollEnabled = false
        
        favoriteTableView = FavoriteListTableView()
        summaryView.addSubview(favoriteTableView)
        favoriteTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        favoriteTableView.isScrollEnabled = false
        favoriteTableView.isHidden = true
        
        tableHeaderView.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: userView.frame.height  + 12 + summaryView.frame.height)
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView).offset(userView.frame.height + 12 + offsetYFit)
        }
        
        view.bringSubview(toFront: navigationBar)
    }
    
    @objc
    func handleSummarySegmentedChange() {
        modeIndex = tabControl.selectedIndex
        tableView.reloadData()
    }

    @objc
    func handleMore() {
        
    }
    
    func loadData() {
        view.toggleSpinView(spinView, visible: true)
        MineService.loadUserIndicator(id: user.id).then{ result -> Void in
            self.dataSource = result
            self.renderView()
        }.always {
            self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func loadPost() {
        PostService.loadList(uid: user.id).then{ result -> Void in
            self.posts = result
        }.always {
            
        }
    }

    func renderView() {
        Shaper.setImage(imageView: userBackgroundView, url: dataSource.user.cover)
        signatureLabel.text = dataSource.user.signature
        tagsView.render(data: dataSource.user.getTags())
        tagsView.snp.updateConstraints { (make) in
            make.width.equalTo(tagsView.frame.width)
            make.height.equalTo(tagsView.frame.height)
        }
        indicatorView.render(data: [
            ("提交编辑", "0"),
            ("收到的喜欢", String(dataSource.like)),
            ("他的关注", String(dataSource.follow)),
            ("关注他的", String(dataSource.follow))
        ])
        
        renderFollowButton()
        
        var poetry = [WikiPoetrySummaryItem]()
        for item in dataSource.history {
            if let p = item.content as? WikiPoetrySummaryItem {
                poetry.append(p)
            }
        }
        self.poetry = poetry
        
        favoriteTableView.data = dataSource.favorite
    }
    
    func renderFollowButton() {
        if isSelf { return }
        if !dataSource.followed {
            followButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.9)
            followButton.setTitleColor(Theme.textColor.white, for: .normal)
            followButton.layer.borderWidth = 0
            followButton.setTitle(" 关注", for: .normal)
            followButton.setImage(UIImage.ionicon(with: Ionicons.mdAdd, textColor: Theme.textColor.white, size: CGSize(width: 16, height: 16)), for: .normal)
        } else {
            followButton.backgroundColor = .clear
            followButton.setTitleColor(Theme.textColor.white.withAlphaComponent(0.85), for: .normal)
            followButton.layer.borderWidth = chatButton.layer.borderWidth
            followButton.layer.borderColor = chatButton.layer.borderColor
            followButton.setImage(nil, for: .normal)
            followButton.setTitle("已关注", for: .normal)
        }
    }
    
    func handleDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        if y <= -offsetYFit {
            userBackgroundView.frame = CGRect(x: 0, y: y, width: view.frame.width, height: userView.frame.height - y)
            userBlackView.frame = userBackgroundView.frame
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
        }
    }
    
    func follow(user: User, follow: Bool) {
        self.dataSource.followed = follow
        self.renderFollowButton()
        MineService.followUser(uid: user.id, id: dataSource.user.id, follow: follow).then{ _ -> Void in
        }.catch { error in
            self.dataSource.followed = !follow
            self.renderFollowButton()
            self.displayToast(message: error.localizedDescription)
        }
    }
    
    @objc
    func handleChat() {
        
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
        print(key)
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

extension UserViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if modeIndex == 0 {
            return posts.count
        } else if modeIndex == 1 {
            return poetry.count
        } else {
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if modeIndex == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Post", for: indexPath) as! PostTableViewCell
            let item = posts[indexPath.row]
            
            cell.render(data: item, controller: self)
            
            cell.pictureView.controller = self
            cell.poetryView.controller = self
            cell.poetryView.didSelected = poetryDidSelect
            
            cell.actionView.didSelected = actionDidSelect
            
            return cell
        } else if modeIndex == 1 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Poetry", for: indexPath) as! WikiPoetryTableViewCell
            let item = poetry[indexPath.row]
            cell.hasBottomSeparator = indexPath.row < poetry.count - 1
            cell.dataSource = item
            return cell
        } else {
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if modeIndex == 0 {
            goPostViewController(posts[indexPath.row])
        } else if modeIndex == 1 {
//            let item = poetry[indexPath.row]
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        handleDidScroll(scrollView)
    }
}
