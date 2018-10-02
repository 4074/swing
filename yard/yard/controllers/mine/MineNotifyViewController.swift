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
    var chatCount: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "我的消息"
        initView()
        loadData()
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
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    func loadData() {
        MineService.loadNotify(uid: user.id).then{ result -> Void in
            self.notify = result
            self.tableView.reloadData()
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
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            return cell
        } else {
            let item = notify[indexPath.row - 1]
            
            if item.targetType == "post" {
                let cell = tableView.dequeueReusableCell(withIdentifier: "Post", for: indexPath) as! MineNotifyTableViewPostCell
                cell.render(data: item)
                cell.hasBottomSeparator = indexPath.row < notify.count
                return cell
            }
            
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

class MineNotifyTableViewChatCell: TableViewSeparatorCell {
    
    var wrapView: UIView!
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var arrowLabel: UILabel!
    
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
            make.top.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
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
        descriptionLabel.text = "暂时没有新通知"
        
        arrowLabel = UILabel()
        wrapView.addSubview(arrowLabel)
        arrowLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        arrowLabel.textColor = Theme.textColor.lightGray
        arrowLabel.setIcon(icon: .ionicons(.iosArrowRight), iconSize: 16)
    }
}

class MineNotifyTableViewFollowCell: TableViewSeparatorCell {
    
    var avatarView: AvatarView!
    var nameLabel: UILabel!
    var signatureLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
        contentView.addSubview(avatarView)
    }
    
}

class MineNotifyTableViewPostCell: TableViewSeparatorCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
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
        iconLabel.font = UIFont.ionicon(of: 12)
        iconLabel.textColor = Theme.textColor.lightGray
        
        postImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        contentView.addSubview(postImageView)
        postImageView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(postImageView.frame.width)
            make.height.equalTo(postImageView.frame.height)
        }
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
            make.top.equalTo(postImageView)
            make.trailing.equalTo(postImageView.snp.leading).offset(-16)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.numberOfLines = 2
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.bottom.equalToSuperview().inset(16)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
    }
    
    func render(data: Notify) {
        iconLabel.text = data.action == "like" ? String.ionicon(with: .iosHeart) : String.ionicon(with: .iosText)
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date, withTime: false)
        titleLabel.text = "0x106d32530.top == UITableViewCellContentView:0x106d31f90.top"
        if let post = data.target as? PostItem, let imageUrl = post.thumbnails.first {
            Shaper.setImage(imageView: postImageView, url: imageUrl)
        }
        
    }
}
