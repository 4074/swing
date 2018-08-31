//
//  DiscoverPostActionView.swift
//  yard
//
//  Created by wen on 2018/8/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostActionView: UIView {
    
    var iconSize = CGSize(width: 20, height: 20)
    var buttonSize = CGSize(width: 60, height: 32)
    var buttons: [UIButton] = []
    var views: [UIView] = []
    
    var shareButton: UIButton!
    var likeButton: UIButton!
    var commentButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        shareButton = UIButton()
        self.addSubview(shareButton)
        shareButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: shareButton)
        shareButton.setImage(UIImage.ionicon(with: .iosOpenOutline, textColor: Theme.textColor.darkGray, size: iconSize), for: .normal)
        
        likeButton = UIButton()
        self.addSubview(likeButton)
        likeButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: likeButton)
        likeButton.setTitleColor(Theme.textColor.red, for: .normal)
        likeButton.setImage(UIImage.ionicon(with: .iosHeart, textColor: Theme.textColor.red, size: iconSize), for: .normal)
        likeButton.setTitle(" 999+", for: .normal)
        
        commentButton = UIButton()
        self.addSubview(commentButton)
        commentButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: commentButton)
        commentButton.setImage(UIImage.ionicon(with: .iosTextOutline, textColor: Theme.textColor.darkGray, size: iconSize), for: .normal)
        commentButton.setTitle(" 48", for: .normal)
    }
    
    func styleButton(button: UIButton) {
        button.setTitleColor(Theme.textColor.gray, for: .normal)
        button.titleLabel?.font = Theme.font.text.withSize(12)
    }
}
