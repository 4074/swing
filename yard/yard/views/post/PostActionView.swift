//
//  PostActionView.swift
//  yard
//
//  Created by wen on 2018/8/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class PostActionView: UIView {
    
    var post: PostItem! {
        didSet {
            commentCount = post.comments.count
        }
    }
    var iconSize = CGSize(width: 20, height: 20)
    var buttonSize = CGSize(width: 60, height: 32)
    let keys: [String] = ["share", "like", "comment"]
    var buttons: [UIButton] = []
    var views: [UIView] = []
    
    var like: Bool = false {
        didSet {
            if like {
                likeButton.setTitleColor(Theme.textColor.red, for: .normal)
                likeButton.setImage(UIImage.ionicon(with: .iosHeart, textColor: Theme.textColor.red, size: iconSize), for: .normal)
            } else {
                likeButton.setTitleColor(Theme.textColor.b2, for: .normal)
                likeButton.setImage(UIImage.ionicon(with: .iosHeartOutline, textColor: Theme.textColor.b2, size: iconSize), for: .normal)
            }
        }
    }
    var likeCount: Int = 0 {
        didSet {
            if likeCount > 0 {
                likeButton.setTitle(" \(likeCount)", for: .normal)
            } else {
                likeButton.setTitle("", for: .normal)
            }
        }
    }
    
    var commentCount: Int = 0 {
        didSet {
            if commentCount > 0 {
                commentButton.setTitle(" \(commentCount)", for: .normal)
            } else {
                commentButton.setTitle("", for: .normal)
            }
        }
    }
    
    var shareButton: UIButton!
    var likeButton: UIButton!
    var commentButton: UIButton!
    
    var didSelected: ((String, PostActionView) -> Void)?
    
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
        shareButton.tag = 0
        
        likeButton = UIButton()
        self.addSubview(likeButton)
        likeButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: likeButton)
        likeButton.tag = 1
        
        commentButton = UIButton()
        self.addSubview(commentButton)
        commentButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: commentButton)
        commentButton.tag = 2
        
        renderImage()
    }
    
    func renderImage() {
        shareButton.setImage(UIImage.ionicon(with: .iosOpenOutline, textColor: Theme.textColor.b2, size: iconSize), for: .normal)
        likeButton.setImage(UIImage.ionicon(with: .iosHeartOutline, textColor: Theme.textColor.b2, size: iconSize), for: .normal)
        commentButton.setImage(UIImage.ionicon(with: .iosTextOutline, textColor: Theme.textColor.b2, size: iconSize), for: .normal)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if #available(iOS 12.0, *) {
            if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
                renderImage()
            }
        } else {
            // Fallback on earlier versions
        }
    }
    
    func styleButton(button: UIButton) {
        button.setTitleColor(Theme.textColor.b2, for: .normal)
        button.titleLabel?.font = Theme.font.text.withSize(12)
        button.addTarget(self, action: #selector(handleButton(_:)), for: .touchUpInside)
    }
    
    @objc
    func handleButton(_ sender: UIButton) {
        if let d = didSelected, sender.tag < keys.count {
            d(keys[sender.tag], self)
        }
    }
}
