//
//  CommentViewController.swift
//  yard
//
//  Created by wen on 2018/9/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class CommentViewController: InputEditorViewController {

    var comment: Comment!
    
    var spacing: CGFloat = 16
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    var lineView: UIView!
    var shareButtonView: ShareButtonView?
    
    var tableView: TouchThroughTableView!
    var tableHeaderView: UIView!
    
    var replyUser: UserLite?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
    }
    
    func initView() {
        initNavigationBar(title: "评论详情")
        
        var tableHeaderHeight: CGFloat = 0
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview().inset(Consts.height.tabBar)
        }
        tableView.register(CommentReplyTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 52, bottom: 0, right: 16)
        tableView.separatorColor = Theme.color.darkBorder
        tableView.rowHeight = UITableViewAutomaticDimension
        tableView.estimatedRowHeight = 120
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        tableHeaderView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.controller = self
        avatarView.render(data: comment.author)
        
        tableHeaderHeight += spacing + avatarView.frame.height
        
        nameButton = NameButton()
        tableHeaderView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.centerY.equalTo(avatarView)
        }
        nameButton.controller = self
        nameButton.render(data: comment.author)
        
        dateLabel = UILabel()
        tableHeaderView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(spacing)
            make.centerY.equalTo(nameButton)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        dateLabel.text = Utils.getDateTextSinceNow(time: comment.time)
        
        contentLabel = UILabel()
        tableHeaderView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(avatarView.snp.bottom).offset(comment.content.isEmpty ? 0 : 12)
            if comment.content.isEmpty {
                make.height.equalTo(0)
            }
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 0
        if !comment.content.isEmpty {
            contentLabel.attributedText = NSAttributedString(string: comment.content, attributes: DiscoverPostTableViewCell.getContentTextAttributes())
            tableHeaderHeight += 12 + comment.content.height(width: view.frame.width - spacing * 2, attributes: DiscoverPostTableViewCell.getContentTextAttributes())
        }
        
        lineView = UIView()
        tableHeaderView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.darkBorder
        lineView.isHidden = comment.reply.isEmpty
        
        tableHeaderHeight += 16
        tableHeaderView.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderHeight)
        tableView.tableHeaderView = tableHeaderView
        tableView.tableFooterView = UIView()
        
        initEditor(y: view.frame.height - Consts.height.tabBar + 52, height: 52, visible: true)
        inputEditor.textView.backgroundColor = Theme.color.grayBackground
        inputEditor.textView.textContainerInset = UIEdgeInsets(top: 7, left: 8, bottom: 7, right: 8)
        inputEditor.setPlaceholder(text: "回复")
    }
    
    func renderView() {
        lineView.isHidden = comment.reply.isEmpty
        tableView.reloadData()
    }

    override func inputWillHide() {
        replyUser = nil
        inputEditor.setPlaceholder(text: "回复")
    }
    
    override func inputDidSend(_ text: String) {
        if let user = AuthServive.user {
            PostService.commentPost(
                uid: user.id,
                rid: comment.rid,
                content: text,
                cid: comment.id,
                reply: replyUser?.id ?? 0
                ).then{ comment -> Void in
                    self.inputEditor.textView.text = ""
                    self.displayToast(message: "发送成功")
                    self.comment.reply = comment.reply
                    self.renderView()
                }.catch { (error) in
                    self.displayToast(message: "发送失败")
                }.always {
                    self.inputEditorMaskView.isHidden = true
            }
        }
    }
}

extension CommentViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return comment.reply.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! CommentReplyTableViewCell
        let reply = comment.reply[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row == comment.reply.count - 1 ? false : true
        cell.render(dataSource: reply, controller: self)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let reply = comment.reply[indexPath.row]
        replyUser = reply.author
        inputEditor.setPlaceholder(text: "回复\(reply.author.username)")
        displayEditor()
    }
}

class CommentReplyTableViewCell: TableViewSeparatorCell {
    
    var spacing: CGFloat = 16
    var avatarWidth: CGFloat = 24
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var replyLabel: UILabel!
    var replyButton: NameButton!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        backgroundColor = Theme.color.lightGrayBackground
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: avatarWidth, height: avatarWidth))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(14)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        
        nameButton = NameButton()
        contentView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.top.equalTo(avatarView).offset(-2)
            make.height.equalTo(18)
        }
        nameButton.setTitleColor(Theme.textColor.green, for: .normal)
        nameButton.setTitleColor(Theme.textColor.green.withAlphaComponent(0.6), for: .highlighted)
        
        replyLabel = UILabel()
        contentView.addSubview(replyLabel)
        replyLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameButton.snp.trailing).offset(4)
            make.centerY.equalTo(nameButton)
        }
        replyLabel.font = Theme.font.text.withSize(14)
        replyLabel.textColor = Theme.textColor.black
        replyLabel.text = "回复"
        
        replyButton = NameButton()
        contentView.addSubview(replyButton)
        replyButton.snp.makeConstraints { (make) in
            make.leading.equalTo(replyLabel.snp.trailing).offset(4)
            make.centerY.equalTo(nameButton)
            make.height.equalTo(18)
        }
        replyButton.setTitleColor(Theme.textColor.green, for: .normal)
        replyButton.setTitleColor(Theme.textColor.green.withAlphaComponent(0.6), for: .highlighted)
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        dateLabel.textAlignment = .right
        
        contentLabel = UILabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameButton)
            make.top.equalTo(nameButton.snp.bottom).offset(10)
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(12)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 0
    }
    
    func render(dataSource: CommentReply, controller: UIViewController? = nil) {
        nameButton.controller = controller
        nameButton.render(data: dataSource.author)
        avatarView.controller = controller
        avatarView.render(data: dataSource.author)
        dateLabel.text = Utils.getDateTextSinceNow(time: dataSource.time)
        
        if let reply = dataSource.reply {
            replyLabel.isHidden = false
            replyButton.isHidden = false
            replyButton.controller = controller
            replyButton.render(data: reply)
        } else {
            replyLabel.isHidden = true
            replyButton.isHidden = true
        }
        
        contentLabel.attributedText = NSAttributedString(string: dataSource.content, attributes: WikiCommentTableViewCell.attributes)
    }
}
