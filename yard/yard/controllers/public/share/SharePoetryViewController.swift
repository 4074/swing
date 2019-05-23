//
//  SharePoetryViewController.swift
//  yard
//
//  Created by wen on 2019/2/1.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class SharePoetryViewController: ShareViewController {

    var poetry: WikiPoetry!
    var isHead: Bool = false
    
    var contentHeight: CGFloat = 0
    var styleView: UIView!
    
    var avatarView: AvatarNameView!
    var descLabel: UILabel!
    var dateLabel: UILabel!
    var cardView: UIView!
    var poetryContentView: WikiPoetryContentView!
    var logoView: LogoView!
    var slonganLabel: UILabel!
    
    override func initView() {
        title = isHead ? "分享藏头诗" : "分享诗词"
        super.initView()
        renderView()
    }

    func renderView() {
        avatarView = AvatarNameView(avatar: AuthServive.user!.avatar, name: AuthServive.user!.username, avatarSize: 20, fontSize: 14, spacing: 8)
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(32)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.nameLabel.font = Theme.font.medium.withSize(14)
        avatarView.nameLabel.textColor = Theme.textColor.black
        contentHeight += 32 + avatarView.frame.height
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.thin.withSize(12)
        dateLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        dateLabel.text = Utils.getDateText(time: Int(Date().timeIntervalSince1970 * 1000), format: "yyyy/M/d")
        
        descLabel = UILabel()
        contentView.addSubview(descLabel)
        descLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView)
            make.top.equalTo(avatarView.snp.bottom).offset(16)
            make.height.equalTo(20)
        }
        descLabel.font = Theme.font.thin.withSize(14)
        descLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        if isHead {
            descLabel.text = "生成了一首藏头诗"
        } else {
            descLabel.text = "觉得这" + (poetry.content.genre == .文 ? "篇" : "首") + poetry.content.genre.rawValue + "值得分享"
        }
        
        contentHeight += 16 + 20
        
        var cardHeight: CGFloat = 0
        cardView = UIView()
        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(descLabel.snp.bottom).offset(32)
            make.height.equalTo(360)
        }
        cardView.backgroundColor = Theme.color.content
        
        cardView.layer.shadowColor = Theme.color.black.cgColor
        cardView.layer.shadowRadius = 16
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = .zero
        cardView.layer.roundCornersWithShadow(radius: 8)
        
        poetryContentView = WikiPoetryContentView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 64, height: 0))
        if isHead {
            poetryContentView.contentFont = Theme.font.text.withSize(18)
        }
        poetryContentView.dataSource = poetry.content
        poetryContentView.renderView()
        cardView.addSubview(poetryContentView)
        poetryContentView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(isHead ? -16 : 32)
            make.width.equalTo(poetryContentView.frame.width)
            make.height.equalTo(poetryContentView.frame.height)
        }
        cardHeight += 32 + poetryContentView.frame.height + (isHead ? 0 : 64)
        
        logoView = LogoView()
        logoView.render()
        cardView.addSubview(logoView)
        logoView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(32)
            make.bottom.equalToSuperview().inset(32)
            make.width.equalTo(logoView.frame.width)
            make.height.equalTo(logoView.frame.height)
        }
        cardHeight += 32 + logoView.frame.height
        
        cardView.snp.updateConstraints { (make) in
            make.height.equalTo(cardHeight)
        }
        contentHeight += 32 + cardHeight
        
        slonganLabel = UILabel()
        contentView.addSubview(slonganLabel)
        slonganLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(cardView.snp.bottom).offset(32)
            make.height.equalTo(20)
        }
        slonganLabel.font = Theme.font.thin.withSize(14)
        slonganLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        slonganLabel.text = "读诗词 · 见众生"
        
        contentHeight += 32 + 20 + 32
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(contentHeight)
        }
        
        showShare(delay: 0.4)
    }
}
