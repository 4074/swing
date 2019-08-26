//
//  HomeCardHotPostView.swift
//  yard
//
//  Created by wen on 2018/12/17.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import VisualEffectView

class HomeCardHotPostView: HomeCardView {

    var avatarView: AvatarView!
    var nameButton: NameButton!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    var imageView: UIImageView!
    var poetryView: PostPoetryView!
    var dataSource: HomeHotPost! {
        didSet {
            render()
        }
    }
    
    func render() {
        super.initView()
        var imageViewInset: CGFloat = 0
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.top.equalToSuperview().inset(32)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        imageViewInset += 32 + 28
        
        nameButton = NameButton()
        contentView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarView)
            make.leading.equalTo(avatarView.snp.trailing).offset(8)
        }

        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalTo(contentView).inset(24)
            make.centerY.equalTo(nameButton)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.b3
        
        contentLabel = UILabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.trailing.equalToSuperview().inset(24)
            make.top.equalTo(avatarView.snp.bottom).offset(dataSource.content.isEmpty ? 0 : 12)
            if dataSource.content.isEmpty {
                make.height.equalTo(0)
            }
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.b1
        contentLabel.numberOfLines = 0
        if !dataSource.content.isEmpty {
            contentLabel.attributedText = NSAttributedString(string: dataSource.content, attributes: PostTableViewCell.getContentTextAttributes())
            imageViewInset += 12 + dataSource.content.height(width: frame.width - 24 * 2, attributes: PostTableViewCell.getContentTextAttributes())
        }
        
        imageViewInset += 24
        imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height - imageViewInset))
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(imageViewInset)
            make.bottom.equalToSuperview()
        }
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        
        if let poetry = dataSource.poetry {
            poetryView = PostPoetryView(frame: CGRect(x: 0, y: 0, width: contentView.frame.width, height: 0))
            poetryView.backgroundClear = true
            poetryView.titleLabel.font = Theme.font.text.withSize(18)
            var attributes = PostPoetryView.getContentTextAttributes()
            attributes[NSAttributedString.Key.font] = Theme.font.text.withSize(16)
            poetryView.render(data: poetry, attributes: attributes, maxHeight: 100)
            let visualEffectView = VisualEffectView(frame: CGRect(x: 0, y: 0, width: contentView.frame.width, height: poetryView.frame.height + 4))
            visualEffectView.colorTint = Theme.color.black
            visualEffectView.colorTintAlpha = 0.4
            visualEffectView.blurRadius = 8
            contentView.addSubview(visualEffectView)
            visualEffectView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.bottom.equalTo(imageView)
                make.height.equalTo(visualEffectView.frame.height)
            }
            
            contentView.addSubview(poetryView)
            poetryView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.bottom.equalTo(imageView)
                make.height.equalTo(poetryView.frame.height)
            }
            poetryView.lineView.backgroundColor = .clear
            poetryView.backgroundColor = .clear
            poetryView.titleLabel.textColor = .white
            poetryView.contentLabel.textColor = .white
            poetryView.layer.cornerRadius = 0
        }
        
        avatarView.render(data: dataSource.author)
        nameButton.render(data: dataSource.author)
        dateLabel.text = Utils.getDateTextSinceNow(time: dataSource.date)
        Shaper.setImage(imageView: imageView, url: dataSource.image)
    }
    
    override func handleSelect() {
        let next = DiscoverPostViewController()
        next.id = dataSource.pid
        controller?.navigationController?.pushViewController(next, animated: true)
    }
}
