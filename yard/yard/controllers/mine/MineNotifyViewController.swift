//
//  MineNotifyViewController.swift
//  yard
//
//  Created by wen on 2018/10/2.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class MineNotifyViewController: BaseViewController {

    var user: User!
    var tableView: UITableView!
    var tableHeaderView: UIView!
    var notify: [Notify] = []
    var chatUnreadCount: Int = 0
    var chatCount: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "我的消息"
        initView()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if isReAppear {
            loadData(isUpdate: true)
        }
    }

    func initView() {
        initNavigationBar()
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.backgroundColor = Theme.color.grayBackground
        tableView.tableFooterView = UIView()
        tableView.register(MineNotifyTableViewChatCell.self, forCellReuseIdentifier: "Chat")
        tableView.register(MineNotifyTableViewPostCell.self, forCellReuseIdentifier: "Post")
        tableView.register(MineNotifyTableViewFollowCell.self, forCellReuseIdentifier: "Follow")
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    func loadData(isUpdate: Bool = false) {
        NotifyService.loadNotify(uid: user.id).then{ result -> Void in
            self.notify = []
//            self.notifyForChat = []
            
            for item in result.notify {
                if item.type == 2 {
                    self.notify.append(item)
                } else if item.type == 3 {
//                    self.notifyForChat.append(item)
                }
            }
            self.chatUnreadCount = result.chat
            self.readNotify()
            if isUpdate {
                self.tableView.reloadRows(at: [IndexPath(item: 0, section: 0)], with: .none)
            } else {
                self.tableView.reloadData()
            }
            
        }
    }
    
    func readNotify() {
        var ids = [Int]()
        for item in notify {
            if item.isRead {
                break
            } else {
                ids += item.ids
            }
        }
        if !ids.isEmpty {
            _ = NotifyService.readNotify(uid: user.id, ids: ids)
        }
    }
    
    @objc
    func handleFollow(sender: FollowButton) {
        if sender.followed {
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            alert.view.tintColor = UIView().tintColor
            
            alert.addAction(UIAlertAction(title: "取消关注", style: .destructive, handler: { (_) in
                self.follow(button: sender)
            }))
            
            alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
            present(alert, animated: true, completion: nil)
        } else {
            self.follow(button: sender)
        }
    }
    
    func follow(button: FollowButton) {
        let index = button.tag
        let item = notify[index - 1]
        if let userForFollow = item.target as? UserForFollow {
            let followResult = !button.followed
            
            button.loading = true
            MineService.followUser(uid: user.id, id: userForFollow.user.id, follow: followResult).then{ _ -> Void in
                button.loading = false
                button.followed = followResult
            }.catch(execute: { (error) in
                button.loading = false
                button.followed = !followResult
                self.displayToast(message: error.localizedDescription)
            })
        }
        
    }
}

extension MineNotifyViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notify.count + 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Chat", for: indexPath) as! MineNotifyTableViewChatCell
            cell.render(count: chatUnreadCount)
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            return cell
        } else {
            let item = notify[indexPath.row - 1]
            
            if item.targetType == "post" {
                let cell = tableView.dequeueReusableCell(withIdentifier: "Post", for: indexPath) as! MineNotifyTableViewPostCell
                
                cell.render(data: item)
                cell.hasBottomSeparator = indexPath.row < notify.count
                cell.avatarGroupView.controller = self
                
                return cell
            } else if item.targetType == "user" {
                if item.action == "follow" {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "Follow", for: indexPath) as! MineNotifyTableViewFollowCell
                    cell.followButton.tag = indexPath.row
                    cell.followButton.addTarget(self, action: #selector(handleFollow(sender:)), for: .touchUpInside)
                    cell.hasBottomSeparator = indexPath.row < notify.count
                    cell.render(data: item)
                    return cell
                }
            }
            
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.row == 0 {
            let controller = ChatListViewController()
            controller.user = user
            navigationController?.pushViewController(controller, animated: true)
        } else {
            let item = notify[indexPath.row - 1]
            
            if item.targetType == "post" {
                if let post = item.target as? PostItem {
                    let controller = DiscoverPostViewController()
                    controller.id = post.id
                    navigationController?.pushViewController(controller, animated: true)
                }
            } else if item.targetType == "user" {
                if item.action == "follow", let u = item.senders.first {
                    MainService.pushUserViewController(navigation: navigationController, user: u)
                }
            }
        }
    }
}

class MineNotifyTableViewChatCell: TableViewSeparatorCell {
    
    var wrapView: UIView!
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var arrowLabel: UILabel!
    var badgeLabel: BadgeLabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        contentView.backgroundColor = Theme.color.grayBackground
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(8)
            make.bottom.equalToSuperview().inset(8)
            make.height.equalTo(72)
        }
        wrapView.backgroundColor = Theme.color.white
        
        iconLabel = UILabel()
        wrapView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        iconLabel.setCornerRadius(20)
        iconLabel.layer.backgroundColor = Theme.color.tint.cgColor
        iconLabel.font = UIFont.ionicon(of: 24)
        iconLabel.textColor = Theme.textColor.white
        iconLabel.text = String.ionicon(with: .iosChatboxes)
        iconLabel.textAlignment = .center
        
        titleLabel = UILabel()
        wrapView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
            make.bottom.equalTo(wrapView.snp.centerY).offset(-2)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.text = "私信"
        
        descriptionLabel = UILabel()
        wrapView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.textColor = Theme.textColor.lightGray
        descriptionLabel.text = "暂时没有新消息"
        
        arrowLabel = UILabel()
        wrapView.addSubview(arrowLabel)
        arrowLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        arrowLabel.textColor = Theme.textColor.lightGray
        arrowLabel.setIcon(icon: .ionicons(.iosArrowRight), iconSize: 16)
        
        badgeLabel = BadgeLabel()
        contentView.addSubview(badgeLabel)
        badgeLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.centerX.equalTo(contentView.snp.trailing).inset(16 + 32)
            make.height.equalTo(badgeLabel.frame.height)
        }
    }
    
    func render(count: Int) {
        arrowLabel.isHidden = count > 0
        badgeLabel.count = count
        descriptionLabel.text = count == 0 ? "暂时没有新消息" : "\(count) 条新消息"
    }
}

class MineNotifyTableViewFollowCell: TableViewSeparatorCell {
    
    var avatarView: AvatarView!
    var titleLabel: UILabel!
    var signatureLabel: UILabel!
    var dateLabel: UILabel!
    var followButton: FollowButton!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.button.isEnabled = false
        
        followButton = FollowButton()
        contentView.addSubview(followButton)
        followButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
            make.width.equalTo(followButton.frame.width)
            make.height.equalTo(followButton.frame.height)
        }
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.bottom.equalTo(avatarView.snp.centerY)
            make.trailing.equalTo(followButton.snp.leading).offset(-16)
            make.height.equalTo(18)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.darkGray
        
        signatureLabel = UILabel()
        contentView.addSubview(signatureLabel)
        signatureLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(avatarView.snp.centerY)
            make.trailing.equalTo(titleLabel)
            make.height.equalTo(16)
        }
        signatureLabel.font = Theme.font.text.withSize(12)
        signatureLabel.textColor = Theme.textColor.gray
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(avatarView.snp.bottom).offset(12)
            make.bottom.equalToSuperview().inset(16)
            make.height.equalTo(14)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
    }
    
    func render(data: Notify) {
        avatarView.render(data: data.senders[0])
        titleLabel.attributedText = NotifyService.getAttributedText(data: data)
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date, withTime: false)
        if let userForFollow = data.target as? UserForFollow {
            followButton.followed = userForFollow.followed
            signatureLabel.text = userForFollow.signature
        } else {
            followButton.followed = false
            signatureLabel.text = ""
        }
        
    }
    
}

class MineNotifyTableViewPostCell: TableViewSeparatorCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var avatarGroupView: AvatarGroupView!
    var dateLabel: UILabel!
    var postImageView: UIImageView!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        iconLabel = UILabel()
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(14)
            make.height.equalTo(18)
        }
        iconLabel.font = UIFont.ionicon(of: 14)
        iconLabel.textColor = Theme.textColor.lightGray
        
        postImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        contentView.addSubview(postImageView)
        postImageView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(postImageView.frame.width)
            make.height.equalTo(postImageView.frame.height)
        }
        postImageView.contentMode = .scaleAspectFill
        postImageView.clipsToBounds = true
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
            make.top.equalTo(postImageView)
            make.trailing.equalTo(postImageView.snp.leading).offset(-16)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.darkGray
        titleLabel.numberOfLines = 2
        
        avatarGroupView = AvatarGroupView(frame: CGRect(x: 0, y: 0, width: 200, height: 44))
        contentView.addSubview(avatarGroupView)
        avatarGroupView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.height.equalTo(avatarGroupView.frame.height)
        }
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(avatarGroupView.snp.bottom).offset(12)
            make.bottom.equalToSuperview().inset(16)
            make.height.equalTo(14)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
    }
    
    func render(data: Notify) {
        iconLabel.text = data.action == "like" ? String.ionicon(with: .iosHeart) : String.ionicon(with: .iosText)
        iconLabel.textColor = data.action == "like" ? Theme.textColor.red : Theme.textColor.green
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date, withTime: false)
        titleLabel.attributedText = NotifyService.getAttributedText(data: data)
        if let post = data.target as? PostItem, let imageUrl = post.thumbnails.first {
            Shaper.setImage(imageView: postImageView, url: imageUrl)
        }
        
        avatarGroupView.render(data: data.senders)
    }
}
