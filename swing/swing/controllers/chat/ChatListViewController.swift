//
//  ChatListViewController.swift
//  yard
//
//  Created by wen on 2018/10/6.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class ChatListViewController: BaseViewController {

    var user: User!
    var chats: [Chat] = []
    var tableView: UITableView!
    var loading: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "私信"
        
        initView()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if isReAppear {
            renderView()
        }
    }
    
    func initView() {
        initNavigationBar()
        addNavigationBarShadow()

        tableView = UITableView()
        tableView.backgroundColor = Theme.color.background
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.register(ChatTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        if let mockView = navigationMockView {
            view.bringSubviewToFront(mockView)
        }
        view.bringSubviewToFront(navigationBar)
    }
    
    func loadData() {
        loading = true
        ChatService.loadChats(uid: user.id).map{ result -> Void in
            for item in result {
                ChatService.chats[item.id] = item
            }
            self.renderView()
            }.catch { (error) in
            self.toast(error: error)
            }.finally {
                self.loading = false
        }
    }
    
    func renderView() {
        chats = ChatService.chats.values.sorted(by: { (a, b) -> Bool in
            return a.date > b.date
        })
        tableView.reloadData()
    }
}

extension ChatListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chats.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ChatTableViewCell
        let item = chats[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row < chats.count - 1
        cell.render(data: item, user: user)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = chats[indexPath.row]
        let controller = ChatDetailViewController()
        controller.user = user
        controller.chat = item
        navigationController?.pushViewController(controller, animated: true)
    }
}

class ChatTableViewCell: TableViewSeparatorCell {
    
    var avatarView: AvatarView!
    var nameLabel: UILabel!
    var messageLabel: UILabel!
    var dateLabel: UILabel!
    var badgeLabel: BadgeLabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setTableViewCell(self)
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        
        badgeLabel = BadgeLabel()
        contentView.addSubview(badgeLabel)
        badgeLabel.snp.makeConstraints { (make) in
            make.centerX.equalTo(avatarView.snp.trailing).offset(-4)
            make.centerY.equalTo(avatarView.snp.top).offset(4)
            make.height.equalTo(badgeLabel.frame.height)
        }
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(8)
            make.top.equalTo(avatarView).inset(2)
        }
        nameLabel.font = Theme.font.text.withSize(16)
        nameLabel.textColor = Theme.textColor.b1
        
        messageLabel = UILabel()
        contentView.addSubview(messageLabel)
        messageLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.bottom.equalTo(avatarView).inset(2)
            make.trailing.equalToSuperview().inset(16)
        }
        messageLabel.font = Theme.font.text.withSize(12)
        messageLabel.textColor = Theme.textColor.b2
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(nameLabel)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.w2
    }
    
    func render(data: Chat, user: User!) {
        avatarView.render(data: data.partner)
        nameLabel.text = data.partner.username
        messageLabel.text = data.content
        dateLabel.text = Utils.getChatDateTextSinceNow(time: data.date)
        badgeLabel.count = data.messages.filter({ (m) -> Bool in
            return !m.isRead && m.receiver.id == user.id
        }).count
    }
    
}
