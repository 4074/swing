//
//  MineTableViewCells.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class MineTableViewAvatarCell: TableViewSeparatorCell {
    
    var avatarView: UIImageView!
    var nameLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.selectedBackgroundView = UIView()
        
        let avatarViewWidth: CGFloat = 48
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: avatarViewWidth, height: avatarViewWidth))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(avatarViewWidth)
            make.height.equalTo(avatarViewWidth)
        }
        avatarView.setCornerRadius(avatarViewWidth / 2)
        avatarView.backgroundColor = Theme.color.grayBackground
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
        }
        nameLabel.setFont(14)
        nameLabel.setTextColor(Theme.textColor.black)
    }
}

class MineTableViewIconCell: TableViewSeparatorCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var centerLabel: UILabel!
    var upLabel: UILabel!
    var downLabel: UILabel!
    var badgeLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
//        iconLabel = UILabel()
//        contentView.addSubview(iconLabel)
//        iconLabel.snp.makeConstraints { make in
//            make.centerY.equalToSuperview()
//            make.leading.equalToSuperview().inset(16)
//            make.height.equalTo(28)
//            make.width.equalTo(28)
//        }
//        iconLabel.font = UIFont.ionicon(of: 28)
//        iconLabel.textColor = Theme.textColor.green
        
        iconLabel = UILabel()
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(28)
            make.height.equalTo(28)
        }
        iconLabel.font = UIFont.ionicon(of: 18)
        iconLabel.textAlignment = .center
        iconLabel.layer.cornerRadius = 14
        iconLabel.layer.masksToBounds = true
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
        }
        titleLabel.setFont(14)
        titleLabel.setTextColor(Theme.textColor.black)
        
        centerLabel = UILabel()
        contentView.addSubview(centerLabel)
        centerLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        centerLabel.font = Theme.font.text.withSize(12)
        centerLabel.textColor = Theme.textColor.dark
        
        upLabel = UILabel()
        contentView.addSubview(upLabel)
        upLabel.snp.makeConstraints { (make) in
            make.bottom.equalTo(contentView.snp.centerY).offset(-2)
            make.trailing.equalToSuperview().inset(16)
        }
        upLabel.font = Theme.font.text.withSize(12)
        upLabel.textColor = Theme.textColor.dark
        
        downLabel = UILabel()
        contentView.addSubview(downLabel)
        downLabel.snp.makeConstraints { (make) in
            make.top.equalTo(contentView.snp.centerY).offset(2)
            make.trailing.equalToSuperview().inset(16)
        }
        downLabel.font = Theme.font.text.withSize(12)
        downLabel.textColor = Theme.textColor.gray
        
        badgeLabel = UILabel()
        contentView.addSubview(badgeLabel)
        badgeLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.centerX.equalTo(contentView.snp.trailing).inset(16 + 32)
            make.height.equalTo(18)
        }
        badgeLabel.font = Theme.font.text.withSize(12)
        badgeLabel.textColor = Theme.textColor.white
        badgeLabel.layer.backgroundColor = Theme.color.red.cgColor
        badgeLabel.setCornerRadius(9)
        badgeLabel.isHidden = true
    }
}
