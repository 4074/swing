//
//  WikiLikeListView.swift
//  yard
//
//  Created by wen on 2018/8/4.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiLikeListView: UIView {

    var iconLabel: UILabel!
    var imageWrapView: UIView!
    var imageViews: [AvatarView] = []
    var countLabel: UILabel!
    
    var imageWidth: CGFloat = 24
    var imageSpacing: CGFloat = 4
    var dataSource: [UserLite] = []
    var height: CGFloat = 60
    
    var controller: UIViewController? {
        didSet {
            for av in imageViews {
                av.controller = controller
            }
        }
    }

    init(width: CGFloat, likes: [UserLite]) {
        super.init(frame: CGRect(x: 0, y: 0, width: width, height: height))
        dataSource = likes
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        iconLabel = UILabel()
        self.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.width.equalTo(16)
        }
        iconLabel.font = UIFont.ionicon(of: 14)
        iconLabel.textColor = Theme.textColor.red
        iconLabel.text = String.ionicon(with: .iosHeart)
        
        imageWrapView = UIView()
        self.addSubview(imageWrapView)
        imageWrapView.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(imageSpacing)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(getImageWrapWidth())
        }
        
        for item in dataSource {
            AddImageView(like: item)
        }
        
        countLabel = UILabel()
        self.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalTo(imageWrapView.snp.trailing).offset(imageSpacing)
        }
        countLabel.font = Theme.font.text.withSize(12)
        countLabel.textColor = Theme.textColor.b2
        countLabel.text = "\(dataSource.count)人喜欢"
        
        toggle()
    }
    
    func toggle() {
        isHidden = dataSource.count == 0
    }
    
    func renderView(likes: [UserLite]) {
        dataSource = likes
        
        for v in imageViews {
            v.removeFromSuperview()
        }
        imageViews.removeAll()
        
        for item in dataSource {
            AddImageView(like: item)
        }
        
        countLabel.text = "\(dataSource.count)人喜欢"
        
        imageWrapView.snp.updateConstraints { (make) in
            make.width.equalTo(getImageWrapWidth())
        }
        
        toggle()
    }
    
    func getImageWrapWidth() -> CGFloat {
        return CGFloat(dataSource.count) * (imageWidth + imageSpacing)
    }
    
    func AddImageView(like: UserLite) {
        if frame.width - 14 - 60 - (CGFloat(imageViews.count + 1) * imageWidth + imageSpacing) < 0 {
            return
        }
        
        let avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: imageWidth, height: imageWidth))
        imageWrapView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.width.equalTo(imageWidth)
            make.height.equalTo(imageWidth)
            if let last = imageViews.last {
                make.leading.equalTo(last.snp.trailing).offset(imageSpacing)
            } else {
                make.leading.equalToSuperview()
            }
        }
        avatarView.render(data: like)
        imageViews.append(avatarView)
        
//        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: imageWidth, height: imageWidth))
//        imageWrapView.addSubview(imageView)
//        imageView.snp.makeConstraints { (make) in
//            make.centerY.equalToSuperview()
//            make.width.equalTo(imageWidth)
//            make.height.equalTo(imageWidth)
//            if let last = imageViews.last {
//                make.leading.equalTo(last.snp.trailing).offset(imageSpacing)
//            } else {
//                make.leading.equalToSuperview()
//            }
//        }
//        imageView.layer.cornerRadius = imageWidth / 2
//        imageView.layer.masksToBounds = true
//        if let url = URL(string: like.avatar) {
//            imageView.hnk_setImageFromURL(url)
//        }
//        imageViews.append(imageView)
    }
}
