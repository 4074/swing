//
//  WikiCommentTableViewCell.swift
//  yard
//
//  Created by wen on 2018/9/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCommentTableViewCell: TableViewSeparatorCell {
    
    var dataSource: Comment!
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var contentLabel: TouchEventLabel!
    var dateLabel: UILabel!
    
    var replyView: UIView!
    var replyLabels: [CommentReplyLabel] = []
    var moreButton: UIButton!
    
    var avatarWidth: CGFloat = 36
    static let replyLabelMaximum: Int = 2
    static var attributes: [NSAttributedString.Key: Any] {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 6
        style.alignment = .justified
        return [
            NSAttributedString.Key.font: Theme.font.text.withSize(14),
            NSAttributedString.Key.paragraphStyle: style
        ]
    }
    
    var didContentSelect: ((Comment) -> Void)?
    var didReplySelect: ((Comment, CommentReply, CommentReplyLabelSelectType) -> Void)?
    var controller: UIViewController?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setTableViewCell(self)
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: avatarWidth, height: avatarWidth))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(18)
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
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.b2
        dateLabel.textAlignment = .right
        
        contentLabel = TouchEventLabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameButton)
            make.top.equalTo(nameButton.snp.bottom).offset(10)
            make.trailing.equalToSuperview().inset(16)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.b1
        contentLabel.numberOfLines = 0
        contentLabel.didSelect = {
            if let d = self.didContentSelect {
                d(self.dataSource)
            }
        }
        contentLabel.activeBackgroundColor = Theme.color.selected
        
        replyView = UIView()
        contentView.addSubview(replyView)
        replyView.snp.makeConstraints { (make) in
            make.leading.equalTo(contentLabel)
            make.trailing.equalTo(contentLabel)
            make.top.equalTo(contentLabel.snp.bottom).offset(8)
            make.height.equalTo(0)
        }
        replyView.backgroundColor = Theme.color.lightGrayBackground
        replyView.setCornerRadius(4)
        
        for _ in 0..<WikiCommentTableViewCell.replyLabelMaximum {
            let textView = CommentReplyLabel()
            replyView.addSubview(textView)
            textView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(12)
                make.trailing.equalToSuperview().inset(8)
                if let last = replyLabels.last {
                    make.top.equalTo(last.label.snp.bottom).offset(8)
                } else {
                    make.top.equalToSuperview().inset(12)
                }
                make.height.equalTo(80)
            }
            replyLabels.append(textView)
        }
        
        moreButton = UIButton()
        replyView.addSubview(moreButton)
        moreButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
            make.height.equalTo(18)
        }
        moreButton.titleLabel?.font = Theme.font.text.withSize(14)
        moreButton.setTitleColor(Theme.textColor.link, for: .normal)
        moreButton.setTitleColor(Theme.textColor.link.withAlphaComponent(0.6), for: .highlighted)
        moreButton.addTarget(self, action: #selector(handleMore), for: .touchUpInside)
    }
    
    @objc
    func handleMore() {
        let controller = CommentViewController()
        controller.comment = dataSource
        self.controller?.navigationController?.pushViewController(controller, animated: true)
    }
    
    func renderView(dataSource: Comment, controller: UIViewController? = nil) {
        self.dataSource = dataSource
        self.controller = controller
        
        nameButton.controller = controller
        nameButton.render(data: dataSource.author)
        avatarView.controller = controller
        avatarView.render(data: dataSource.author)
        dateLabel.text = Utils.getDateTextSinceNow(time: dataSource.time)
        
        contentLabel.attributedText = NSAttributedString(string: dataSource.content, attributes: WikiCommentTableViewCell.attributes)
        
        for (index, label) in replyLabels.enumerated() {
            if index < dataSource.reply.count {
                label.isHidden = false
                label.render(data: dataSource.reply[index])
                if let d = didReplySelect {
                    label.didSelect = { (comment, type) in
                        d(dataSource, comment, type)
                    }
                }
            } else {
                label.isHidden = true
            }
        }
        
        if dataSource.reply.count > replyLabels.count {
            moreButton.isHidden = false
            moreButton.setTitle("共\(dataSource.reply.count)条回复 > ", for: .normal)
        } else {
            moreButton.isHidden = true
        }
        
        replyView.snp.updateConstraints { (make) in
            make.height.equalTo(WikiCommentTableViewCell.getReplyHeight(width: DeviceInfo.resolution.width - 100, comment: dataSource))
        }
    }
    
    static func getHeight(width: CGFloat, dataSource: Comment) -> CGFloat {
        let textWidth = width - 16 - 36 - 12 - 16
        let textHeight = dataSource.content.height(width: textWidth, attributes: attributes)
//        textHeight = textHeight == 23 ? 17 : textHeight
        let contentHeight = 18 + 16 + 10 + textHeight + 16
        var replyHeight = getReplyHeight(width: textWidth - 20, comment: dataSource)
        replyHeight = replyHeight > 0 ? (replyHeight + 8) : 0
        
        return contentHeight + replyHeight
    }
    
    static func getReplyHeight(width: CGFloat, comment: Comment) -> CGFloat {
        var replyHeight: CGFloat = 0
        
        for (index, reply) in comment.reply.enumerated() {
            if index < replyLabelMaximum {
                if index == 0 {
                    replyHeight += 12
                } else {
                    replyHeight += 8
                }
                let text = reply.getText()
                var h = text.height(width: width, attributes: attributes)
                h = h == 23 ? 17 : h
                replyHeight += h
            }
        }
        
        if comment.reply.count > replyLabelMaximum {
            replyHeight += 26
        }
        
        if replyHeight > 0 {
            replyHeight += 12
        }
        
        return replyHeight
    }
}
