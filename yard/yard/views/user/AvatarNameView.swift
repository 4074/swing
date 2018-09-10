//
//  AvatarNameView.swift
//  yard
//
//  Created by wen on 2018/8/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class AvatarNameView: UIView {

    var imageView: UIImageView!
    var nameLabel: UILabel!
    var avatarSize: CGFloat = 20
    var fontSize: CGFloat = 12
    var labelFont = Theme.font.text
    var spacing: CGFloat = 4

    init(avatar: String, name: String, avatarSize: CGFloat = 20, fontSize: CGFloat = 12, spacing: CGFloat = 4) {
        super.init(frame: .zero)
        
        self.avatarSize = avatarSize
        self.fontSize = fontSize
        self.spacing = spacing
        labelFont = Theme.font.text.withSize(fontSize)

        initView()
        renderView(avatar: avatar, name: name)
    }
    
    func initView() {
        imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: avatarSize, height: avatarSize))
        self.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(imageView.frame.width)
            make.height.equalTo(imageView.frame.height)
        }
        imageView.layer.cornerRadius = imageView.frame.width / 2
        imageView.layer.masksToBounds = true
        
        nameLabel = UILabel()
        self.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(imageView)
            make.leading.equalTo(imageView.snp.trailing).offset(spacing)
        }
        nameLabel.font = labelFont
        nameLabel.textColor = Theme.textColor.darkGray
    }
    
    func renderView(avatar: String, name: String) {
        let width = imageView.frame.width + spacing + name.width(withConstrainedHeight: imageView.frame.height, font: labelFont)
        frame = CGRect(x: 0, y: 0, width: width, height: imageView.frame.height)
        
        Shaper.setImage(imageView: imageView, url: avatar)
        nameLabel.text = name
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
