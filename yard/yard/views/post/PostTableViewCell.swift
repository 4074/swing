//
//  PostTableViewCell.swift
//  yard
//
//  Created by wen on 2018/8/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class PostTableViewCell: TableViewSeparatorCell {
    
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var wrapView: UIView!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    var pictureView: PictureView!
    var poetryView: PostPoetryView!
    var actionView: PostActionView!
    var lineView: UIView!
    
    static let spacing: CGFloat = 16
    var lineHeight: CGFloat = 12
    let width: CGFloat = DeviceInfo.resolution.width
    var dataSource: PostItem!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        let spacing = PostTableViewCell.spacing
        
        lineView = UIView()
        contentView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(lineHeight)
        }
        lineView.backgroundColor = Theme.color.background
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.bottom.equalTo(lineView.snp.top)
        }
        
        nameButton = NameButton()
        wrapView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.centerY.equalTo(avatarView)
            make.height.equalTo(18)
        }
        
        dateLabel = UILabel()
        wrapView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(nameButton)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        
        contentLabel = UILabel()
        wrapView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(avatarView.snp.bottom)
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 0
        
        pictureView = PictureView(width: width - (8 + 28) - spacing * 2, data: [])
        wrapView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalTo(contentLabel.snp.bottom).offset(8)
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        
        poetryView = PostPoetryView(frame: CGRect(x: 0, y: 0, width: width - (8 + 28) - spacing * 2, height: PostPoetryView.minHeight))
        wrapView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(pictureView.snp.bottom).offset(12)
            make.height.equalTo(90)
        }
        
        actionView = PostActionView()
        wrapView.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(poetryView.snp.bottom).offset(8)
            make.bottom.equalToSuperview().inset(4)
            make.height.equalTo(32)
        }
    }
    
    func render(data: PostItem, controller: UIViewController?) {
        dataSource = data
        
        nameButton.controller = controller
        nameButton.render(data: dataSource.author)
        avatarView.controller = controller
        avatarView.render(data: dataSource.author)
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date)
        
        contentLabel.attributedText = NSAttributedString(string: data.content, attributes: PostTableViewCell.getContentTextAttributes())
        if !data.images.isEmpty {
            pictureView.isHidden = false
            pictureView.render(data: data.images, thumbnail: data.images.count == 1 ? data.images : data.thumbnails, size: data.imageSizes)
            pictureView.snp.updateConstraints { (make) in
                make.top.equalTo(contentLabel.snp.bottom).offset(8)
                make.width.equalTo(pictureView.frame.width)
                make.height.equalTo(pictureView.frame.height)
            }
        } else {
            pictureView.isHidden = false
            pictureView.snp.updateConstraints { (make) in
                make.top.equalTo(contentLabel.snp.bottom).offset(0)
                make.width.equalTo(0)
                make.height.equalTo(0)
            }
        }
        
        if let p = data.poetry {
            poetryView.isHidden = false
            poetryView.render(data: p)
            poetryView.snp.updateConstraints { (make) in
                make.height.equalTo(poetryView.frame.height)
                make.top.equalTo(pictureView.snp.bottom).offset(data.images.isEmpty ? 8 : 12)
            }
        } else {
            poetryView.isHidden = true
            poetryView.snp.updateConstraints { (make) in
                make.height.equalTo(0)
                make.top.equalTo(pictureView.snp.bottom).offset(0)
            }
        }
        
        
        actionView.post = data
        actionView.likeCount = data.likes.count
        if let user = AuthServive.user {
            actionView.like = data.likes.contains { (item) -> Bool in
                return item.id == user.id
            }
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        lineView.backgroundColor = Theme.color.background
        poetryView.setLineColor()
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        lineView.backgroundColor = Theme.color.background
        poetryView.setLineColor()
    }
    
    static func getContentTextAttributes() -> [NSAttributedString.Key: Any] {
        let style = NSMutableParagraphStyle()
//        style.lineSpacing = 4
        style.lineHeightMultiple = 1.2
        style.alignment = .justified
        
        return [
            NSAttributedString.Key.font: Theme.font.text.withSize(16),
            NSAttributedString.Key.paragraphStyle: style
        ]
    }
    
    static func computeHeight(width: CGFloat, data: PostItem) -> CGFloat {
        let wrapWidth = width - (8 + 28) - spacing * 2
        var height = spacing + 28 + 0
        
        if !data.content.isEmpty {
            let contentHeight = data.content.height(
                width: wrapWidth,
                attributes: getContentTextAttributes()
            )
            
            height += contentHeight
            height += 8
        } else {
            height += 12
        }
        
        if !data.images.isEmpty {
            height += PictureView.computeSize(width: wrapWidth, data: data.images, size: data.imageSizes).view.height
            height += 12
        }
        
        if data.poetry != nil {
            height += PostPoetryView.computeHeight(width: wrapWidth, data: data.poetry, minHeight: 0).view
            height += 12
        }
        
        height += 8
        height += 32 + 4
        
        return height // (data.images.count == 1 ? 338 : 228) + 144
    }
}
