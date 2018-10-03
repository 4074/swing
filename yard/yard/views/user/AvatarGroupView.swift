//
//  AvatarGroupView.swift
//  yard
//
//  Created by wen on 2018/10/3.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class AvatarGroupView: UIView {

    var max: Int = 3
    var avatarViews: [AvatarView] = []
    var moreButton: UIButton?
    var borderWidth: CGFloat = 4
    var dataSource: [UserLite] = []
    var controller: UIViewController?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(data: [UserLite]) {
        dataSource = data
        for item in avatarViews {
            item.removeFromSuperview()
        }
        avatarViews = []
        moreButton?.removeFromSuperview()
        
        for (index, user) in data.enumerated() {
            let x = CGFloat(index) * 0.7 * frame.height
            
            if index < max {
                let avatarView = AvatarView(frame: CGRect(x: x, y: 0, width: frame.height, height: frame.height))
                avatarView.button.setCornerRadius(frame.height / 2)
                avatarView.button.layer.borderWidth = borderWidth
                avatarView.button.layer.borderColor = Theme.color.white.cgColor
                
                let imageViewFrame = CGRect(x: borderWidth, y: borderWidth, width: frame.height - borderWidth * 2, height: frame.height - borderWidth * 2)
                avatarView.imageView.frame = imageViewFrame
                avatarView.imageView.layer.cornerRadius = imageViewFrame.height / 2
                
                avatarView.render(data: user)
                avatarView.didSelect = { u -> Void in
                    self.handle()
                }
                self.addSubview(avatarView)
                avatarViews.append(avatarView)
            } else {
                let moreLabel = UILabel(frame: CGRect(x: x, y: 0, width: frame.height, height: frame.height))
                moreLabel.layer.backgroundColor = Theme.textColor.lightGray.cgColor
                moreLabel.setCornerRadius(frame.height / 2)
                self.addSubview(moreLabel)
                
                moreButton = UIButton(frame: CGRect(x: x, y: 0, width: frame.height, height: frame.height))
                moreButton?.setCornerRadius(frame.height / 2)
                moreButton?.layer.borderWidth = borderWidth
                moreButton?.layer.borderColor = Theme.color.white.cgColor
                moreButton?.titleLabel?.font = UIFont.ionicon(of: 24)
                moreButton?.setTitleColor(Theme.textColor.white, for: .normal)
                moreButton?.setTitle(String.ionicon(with: .iosMore), for: .normal)
                
                moreButton?.addTarget(self, action: #selector(handle), for: .touchUpInside)
                
                self.addSubview(moreButton!)
                break
            }
        }
    }
    
    @objc
    func handle() {
        guard let user = AuthServive.user, let c = controller else {
            return
        }
        let to = UserListViewController()
        to.user = user
        to.users = dataSource
        c.navigationController?.pushViewController(to, animated: true)
    }
}
