//
//  ChatDetailViewController.swift
//  yard
//
//  Created by wen on 2018/10/7.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class ChatDetailViewController: InputEditorViewController {

    var user: User!
    var chat: Chat!
    var messages: [ChatMessage] = []
    
    var tableView: ChatMessageTableView!
    var tableHeight: (normal: CGFloat, withKeyboard: CGFloat) = (0, 0)
    var dateShown: Int = 0
    var placeholder: String = ""
    var autoFocus: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = chat.partner.username
        initView()
        if !placeholder.isEmpty {
            inputEditor.setPlaceholder(text: placeholder)
        }
        
        if chat.id < 0 {
            loadChat()
        } else {
            setMessages()
            renderTableView()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if autoFocus {
            autoFocus = false
            inputEditor.textView.becomeFirstResponder()
        }
        
        SocketService.onChatMessage(id: chat.id) { (message) in
            var m = message
            m.isRead = true
            _ = self.appendMessage(message: m)
            self.tableView.data = self.messages
            _ = ChatService.read(uid: self.user.id, chat: self.chat, ids: [m.id])
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        SocketService.offChatMessage(id: chat.id)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        chat.messages = messages.filter({ (item) -> Bool in
            return !item.isDateMessage()
        })
        if let last = chat.messages.last {
            chat.content = last.content
            chat.date = last.date
        }
        
        ChatService.chats[chat.id] = chat
    }
    
    func loadChat() {
        _ = ChatService.loadChat(id: chat.id, uid: user.id, partner: chat.partner.id).map{ result -> Void in
            if result.id > 0 {
                self.chat = result
                self.setMessages()
                self.renderTableView()
            }
        }
    }
    
    func initView() {
        initNavigationBar()
        
        tableHeight.normal = view.frame.height - Consts.height.navigationBar - Consts.height.tabBar
        tableView = ChatMessageTableView(frame: CGRect(x: 0, y: Consts.height.navigationBar, width: view.frame.width, height: tableHeight.normal))
        view.addSubview(tableView)
        tableView.ower = user.toLite()
        tableView.controller = self
        
        initEditor(y: view.frame.height - Consts.height.tabBar + 52, height: 52, visible: true)
        inputEditor.textView.backgroundColor = Theme.color.background
        inputEditor.textView.textContainerInset = UIEdgeInsets(top: 7, left: 8, bottom: 7, right: 8)
        inputEditor.setPlaceholder(text: "")
        inputEditor.autoClose = false
    }
    
    func renderTableView() {
        tableView.data = messages
        scrollToBottom()
    }
    
    func scrollToBottom(animated: Bool = false) {
        tableView.setContentOffset(CGPoint(x: 0, y: max(tableView.contentSize.height - tableView.frame.height, 0)), animated: animated)
    }
    
    func setMessages() {
        var ids = [Int]()
        
        if let chat = ChatService.chats[chat.id] {
            for (index, item) in chat.messages.enumerated() {
                var m = item
                if item.receiver.id == user.id && !item.isRead {
                    ids.append(item.id)
                    ChatService.chats[chat.id]?.messages[index].isRead = true
                    m.isRead = true
                }
                _ = appendMessage(message: m)
            }
        } else {
            for item in chat.messages {
                _ = appendMessage(message: item)
            }
        }
        
        if !ids.isEmpty {
            _ = ChatService.read(uid: user.id, chat: chat, ids: ids)
        }
    }
    
    func appendMessage(message: ChatMessage) -> Int {
        if message.date - dateShown >= 10 * 60 * 1000 {
            dateShown = message.date
            messages.append(message.getDateMessage())
        }
        messages.append(message)
        return messages.count - 1
    }
    
    override func keyboardWillShow(height: CGFloat) {
        let height = height + 52
        tableHeight.withKeyboard = view.frame.height - Consts.height.navigationBar - height
        tableView.frame = CGRect(x: tableView.frame.minX, y: tableView.frame.minY, width: tableView.frame.width, height: tableHeight.withKeyboard)
        scrollToBottom()
    }
    
    override func inputWillHide() {
        super.inputWillHide()
        tableView.frame = CGRect(x: tableView.frame.minX, y: tableView.frame.minY, width: tableView.frame.width, height: tableHeight.normal)
    }
    
    override func inputDidSend(_ text: String) {
        inputEditor.textView.text = ""
        var message = ChatMessage(
            id: 0,
            sender: user.toLite(),
            receiver: chat.partner,
            content: text,
            date: Utils.getTimestamp(),
            isRead: false,
            status: .loading
        )
        let index = appendMessage(message: message)

        tableView.data = messages
        scrollToBottom()
        
        ChatService.send(message: message).map{ result -> Void in
            self.messages[index] = result
            self.tableView.data = self.messages
            }.catch { (error) in
                message.status = .fail
                self.toast(error: error)
        }
        
        
    }

}

class ChatMessageTableView: UITableView {
    
    var ower: UserLite!
    var data = [ChatMessage]() {
        didSet {
            reloadData()
            if !data.isEmpty {
                let indexPath = IndexPath(row: data.count - 1, section: 0)
                scrollToRow(at: indexPath, at: .none, animated: true)
            }
        }
    }
    var controller: BaseViewController?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.background
        register(ChatMessageTableViewCell.self, forCellReuseIdentifier: "Cell")
        register(ChatMessageRightTableViewCell.self, forCellReuseIdentifier: "Right")
        register(ChatDateTableViewCell.self, forCellReuseIdentifier: "Date")
        
        rowHeight = UITableView.automaticDimension
        separatorStyle = .none
        estimatedRowHeight = 60
        tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 16))
        allowsSelection = false
        
        dataSource = self
        delegate = self
        
        cellLayoutMarginsFollowReadableWidth = false
    }
}

extension ChatMessageTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = data[indexPath.row]
        
        if item.isDateMessage() {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Date", for: indexPath) as! ChatDateTableViewCell
            cell.render(text: item.content)
            return cell
        }
        
        if item.sender.id == ower.id {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Right", for: indexPath) as! ChatMessageRightTableViewCell
            cell.avatarView.render(data: item.sender)
            cell.avatarView.controller = controller
            cell.textView.text = item.content
            
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ChatMessageTableViewCell
            cell.avatarView.render(data: item.sender)
            cell.avatarView.controller = controller
            cell.textView.text = item.content
            
            return cell
        }
        
    }
}

class ChatDateTableViewCell: UITableViewCell {
    
    var dateLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = .clear
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
            make.height.equalTo(20)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.b2
        dateLabel.backgroundColor = Theme.color.selected
        dateLabel.setCornerRadius(4)
    }
    
    func render(text: String) {
        dateLabel.text = "  \(text)  "
    }
}

class ChatMessageTableViewCell: UITableViewCell {
    
    var avatarView: AvatarView!
    let textView = UITextView()
    var direction: String = "left"
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = .clear
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            if direction == "left" {
                make.leading.equalToSuperview().inset(8)
            } else {
                make.trailing.equalToSuperview().inset(8)
            }
            
            make.top.equalToSuperview().inset(8)
            make.width.equalTo(36)
            make.height.equalTo(36)
        }
        avatarView.layer.cornerRadius = 18
        avatarView.layer.masksToBounds = true
        avatarView.backgroundColor = Theme.textColor.w2
        
        contentView.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            if direction == "left" {
                make.leading.equalToSuperview().inset(52)
                make.trailing.lessThanOrEqualToSuperview().inset(52)
            } else {
                make.trailing.equalToSuperview().inset(52)
                make.leading.greaterThanOrEqualToSuperview().inset(52)
            }
            make.top.equalTo(avatarView)
            make.height.greaterThanOrEqualTo(36)
            make.bottom.equalToSuperview().inset(8)
        }
        textView.backgroundColor = Theme.color.content
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.contentInset = .zero
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 6, bottom: 10, right: 6)
        textView.setCornerRadius(6)
        textView.font = Theme.font.text.withSize(16)
        textView.textColor = Theme.textColor.b1
    }
}

class ChatMessageRightTableViewCell: ChatMessageTableViewCell {
    
    override func initView() {
        direction = "right"
        super.initView()
        textView.backgroundColor = Theme.color.yixinList.green.dark
        textView.textColor = Theme.textColor.black
    }
    
}
