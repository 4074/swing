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
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.selectedBackgroundView = UIView()
        self.selectedBackgroundView?.backgroundColor = Theme.color.grayBackgroundCellSelected
        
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
    }
}
