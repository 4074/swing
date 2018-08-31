//
//  DiscoverPostTableViewCell.swift
//  yard
//
//  Created by wen on 2018/8/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostTableViewCell: UITableViewCell {
    
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    var wrapView: UIView!
    var dateLabel: UILabel!
    var textView: UITextView!
    var pictureView: PictureView!
    var poetryView: DiscoverPostPoetryView!
    var actionView: DiscoverPostActionView!
    var lineView: UIView!
    
    var spacing: CGFloat = 16
    var lineHeight: CGFloat = 12
    let width: CGFloat = DeviceInfo.resolution.width
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
        lineView = UIView()
        contentView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(lineHeight)
        }
        lineView.backgroundColor = Theme.color.grayBackground
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
        contentView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.bottom.equalTo(lineView.snp.top)
        }
        
        nameLabel = UILabel()
        wrapView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.centerY.equalTo(avatarImageView)
        }
        nameLabel.font = Theme.font.text.withSize(14)
        nameLabel.textColor = Theme.textColor.darkGray
        
        dateLabel = UILabel()
        wrapView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(nameLabel)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        
        textView = UITextView()
        wrapView.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(4)
            make.height.equalTo(20)
        }
        textView.font = Theme.font.text.withSize(16)
        textView.textColor = Theme.textColor.black
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.isEditable = false
        
        pictureView = PictureView(width: width - (8 + 28) - spacing * 2, data: [])
        wrapView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalTo(textView.snp.bottom).offset(8)
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        
        poetryView = DiscoverPostPoetryView()
        wrapView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(pictureView.snp.bottom).offset(12)
            make.height.equalTo(90)
        }
        
        actionView = DiscoverPostActionView()
        wrapView.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(4)
            make.height.equalTo(32)
        }
    }
    
    func render(data: PostItem) {
        Shaper.setImage(imageView: avatarImageView, url: data.author.avatar)
        nameLabel.text = data.author.username
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date)
        textView.text = data.content
        pictureView.render(data: data.images)
        pictureView.snp.updateConstraints { (make) in
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        poetryView.render(data: data.poetry)
        poetryView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryView.frame.height)
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        lineView.backgroundColor = Theme.color.grayBackground
        poetryView.setLineColor()
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        lineView.backgroundColor = Theme.color.grayBackground
        poetryView.setLineColor()
    }
    
    static func computeHeight(data: PostItem) -> CGFloat {
        return (data.images.count == 1 ? 338 : 228) + 144
    }
}
