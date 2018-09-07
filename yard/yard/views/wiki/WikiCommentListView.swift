//
//  WikiCommentView.swift
//  yard
//
//  Created by wen on 2018/8/4.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ActiveLabel

class WikiCommentListView: UIView {

    var lineView: UIView!
    var tableView: TouchThroughTableView!
    var dataSource: [Comment] = [] {
        didSet {
            lineView.isHidden = dataSource.isEmpty
            tableView.reloadData()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        lineView = UIView()
        self.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.grayBorder
        lineView.isHidden = true
        
        tableView = TouchThroughTableView()
        self.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        tableView.tableFooterView = UIView()
        tableView.register(WikiCommentTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 64, bottom: 0, right: 16)
        tableView.separatorColor = Theme.color.grayBorder
        tableView.isScrollEnabled = false
        
        self.bringSubview(toFront: lineView)
    }

    func getHeight() -> CGFloat {
        var height: CGFloat = 0
        for item in dataSource {
            height += WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: item)
        }
        return height
    }
}

extension WikiCommentListView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCommentTableViewCell
        let comment = dataSource[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row == dataSource.count - 1 ? false : true
        cell.renderView(dataSource: comment)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let comment = dataSource[indexPath.row]
        let height = WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: comment)
        
        return height
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}

class UnselectableTextView: UITextView {
    override func becomeFirstResponder() -> Bool {
        return false
    }
}

extension ActiveLabel {
    
    override open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        super.hitTest(point, with: event)
        return nil
    }
    
}

class WikiCommentTableViewCell: TableViewSeparatorCell {
    
    var avatarView: UIImageView!
    var nameLabel: UILabel!
    var contentLabel: UILabel!
    var dateLabel: UILabel!
    
    var replyView: UIView!
    var replyLabels: [ActiveLabel] = []
    var moreButton: UIButton!
    
    var avatarWidth: CGFloat = 36
    static let replyLabelMaximum: Int = 6
    static var attributes: [NSAttributedStringKey: Any] {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 6
        return [
            NSAttributedStringKey.font: Theme.font.text.withSize(14),
            NSAttributedStringKey.paragraphStyle: style
        ]
    }
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: avatarWidth, height: avatarWidth))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(18)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.layer.cornerRadius = avatarWidth / 2
        avatarView.layer.masksToBounds = true
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.top.equalTo(avatarView).offset(-2)
            make.height.equalTo(18)
        }
        nameLabel.font = Theme.font.text.withSize(16)
        nameLabel.textColor = Theme.textColor.green
        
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
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameLabel.snp.bottom).offset(10)
            make.trailing.equalToSuperview().inset(16)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 0
        
        replyView = UIView()
        contentView.addSubview(replyView)
        replyView.snp.makeConstraints { (make) in
            make.leading.equalTo(contentLabel)
            make.trailing.equalTo(contentLabel)
            make.top.equalTo(contentLabel.snp.bottom).offset(8)
            make.bottom.equalToSuperview().inset(12)
        }
        replyView.backgroundColor = Theme.color.grayBackground.withAlphaComponent(0.5)
        replyView.setCornerRadius(4)
        
        for _ in 0..<WikiCommentTableViewCell.replyLabelMaximum {
            let textView = ActiveLabel()
            replyView.addSubview(textView)
            textView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(12)
                make.trailing.equalToSuperview().inset(8)
                if let last = replyLabels.last {
                    make.top.equalTo(last.snp.bottom).offset(8)
                } else {
                    make.top.equalToSuperview().inset(12)
                }
            }
            textView.font = Theme.font.text.withSize(14)
            textView.textColor = Theme.textColor.darkGray
            textView.numberOfLines = 0
            textView.lineSpacing = 6
            textView.isUserInteractionEnabled = true
            replyLabels.append(textView)
        }
    }
    
    func renderView(dataSource: Comment) {
        nameLabel.text = dataSource.author.username
        Shaper.setImage(imageView: avatarView, url: dataSource.author.avatar)
        dateLabel.text = Utils.getDateTextSinceNow(time: dataSource.time)
        
        contentLabel.attributedText = NSAttributedString(string: dataSource.content, attributes: WikiCommentTableViewCell.attributes)
        
        for (index, reply) in dataSource.reply.enumerated() {
            if index < replyLabels.count {
                let label = replyLabels[index]
                let text = "\(reply.author.username) 回复 \(reply.reply.username) \(reply.content)"
                
                let authorType = ActiveType.custom(pattern: "\(reply.author.username)")
                let replyType = ActiveType.custom(pattern: "\(reply.reply.username)")
                label.enabledTypes = [.mention, .hashtag, .url, authorType]
                label.customColor[authorType] = Theme.textColor.green
                label.customSelectedColor[authorType] = Theme.textColor.green.withAlphaComponent(0.8)
                label.customColor[replyType] = Theme.textColor.green
                label.customSelectedColor[replyType] = Theme.textColor.green.withAlphaComponent(0.8)
                
                label.text = text
                
                label.handleCustomTap(for: authorType) { element in
                    print("Custom type tapped: \(element)")
                }
//                label.handleCustomTap(for: replyType) { element in
//                    print("Custom type tapped: \(element)")
//                }
            }
        }
    }
    
    static func getHeight(width: CGFloat, dataSource: Comment) -> CGFloat {
        let textWidth = width - 48 - 32
        let contentHeight = 18 + 16 + 10 + dataSource.content.height(width: textWidth, attributes: attributes) + 10
        
        var replyHeight: CGFloat = 0
        for (index, reply) in dataSource.reply.enumerated() {
            if index < replyLabelMaximum {
                if index == 0 {
                    replyHeight += 12
                } else {
                    replyHeight += 8
                }
                replyHeight += reply.content.height(width: textWidth - 20, attributes: attributes)
            }
        }
        if replyHeight > 0 {
            replyHeight += 24
        }
        
        return contentHeight + replyHeight
    }
}
