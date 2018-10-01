//
//  UserTopView.swift
//  yard
//
//  Created by wen on 2018/9/30.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class UserTopView: UIView {

    var contentView: UIView!
    var avatarNameView: AvatarNameView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.color.white
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(user: User) {
        let userBackgroundView = UIImageView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
        addSubview(userBackgroundView)
        userBackgroundView.contentMode = .scaleAspectFill
        userBackgroundView.layer.masksToBounds = true
        
        let userBlackView = UIView(frame: userBackgroundView.frame)
        addSubview(userBlackView)
        userBlackView.backgroundColor = Theme.color.black.withAlphaComponent(0.2)

        if let url = URL(string: user.cover) {
            userBackgroundView.hnk_setImageFromURL(url, placeholder: nil, format: nil, failure: { (_) in
                
            }) { (image) in
                let blurRadius: CGFloat = 6
                if let blur = CIFilter(name: "CIGaussianBlur") {
                    let image = image.resize(to: self.frame.size, type: UIView.ContentMode.topLeft)
                    blur.setValue(CIImage(image: image), forKey: kCIInputImageKey)
                    blur.setValue(blurRadius, forKey: kCIInputRadiusKey)
                    
                    let ciContext  = CIContext(options: nil)
                    let result = blur.value(forKey: kCIOutputImageKey) as! CIImage
                    
                    let cgImage = ciContext.createCGImage(result, from: self.bounds)!
                    
                    let filteredImage = UIImage(cgImage: cgImage)
                    userBackgroundView.image = filteredImage
                } else {
                    userBackgroundView.image = image
                }
            }
        }
        
        contentView = UIView()
        addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(44)
        }
        
        avatarNameView = AvatarNameView(avatar: user.avatar, name: user.username, avatarSize: 28, fontSize: 16, spacing: 8)
        avatarNameView.nameLabel.textColor = Theme.textColor.white
        contentView.addSubview(avatarNameView)
        avatarNameView.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
            make.width.equalTo(avatarNameView.frame.width)
            make.height.equalTo(avatarNameView.frame.height)
        }
    }

}
