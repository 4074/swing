//
//  AvatarView.swift
//  yard
//
//  Created by wen on 2018/9/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class AvatarView: UIView {
    
    var imageView: UIImageView!
    var button: UIButton!
    var enableToUserView: Bool = true
    var dataSource: UserLite?
    var controller: UIViewController?
    
    var didSelect: ((UserLite) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        initView()
    }
    
    func initView() {
        imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.width))
        addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(imageView.frame.width)
            make.height.equalTo(imageView.frame.height)
        }
        imageView.layer.cornerRadius = imageView.frame.width / 2
        imageView.layer.masksToBounds = true
        
        button = UIButton()
        addSubview(button)
        button.snp.makeConstraints { (make) in
            make.edges.equalTo(imageView)
        }
        button.addTarget(self, action: #selector(handle), for: .touchUpInside)
    }
    
    @objc
    func handle() {
        if let user = dataSource {
            if enableToUserView {
                MainService.pushUserViewController(navigation: controller?.navigationController, user: user)
            }
            didSelect?(user)
        }
    }
    
    func render(data: UserLite) {
        if dataSource?.avatar != data.avatar {
            Shaper.setImage(imageView: imageView, url: data.avatar)
        }
        dataSource = data
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
