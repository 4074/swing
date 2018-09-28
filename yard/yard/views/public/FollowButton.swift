//
//  FollowButton.swift
//  yard
//
//  Created by wen on 2018/8/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FollowButton: UIButton {

    var followed: Bool = false {
        didSet {
            setTitleColor(followed ? Theme.textColor.gray : Theme.textColor.white, for: .normal)
            setTitle(followed ? "已关注" : (String.ionicon(with: .mdAdd) + " 关注"), for: .normal)
            setBackgroundColor()
        }
    }
    
    var loading: Bool = false {
        didSet {
            if loading {
                aiView.color = followed ? Theme.color.tint : Theme.color.white
                aiView.isHidden = false
                aiView.startAnimating()
            } else {
                aiView.isHidden = true
                aiView.stopAnimating()
            }
        }
    }
    var aiView: UIActivityIndicatorView!
    
    override init(frame: CGRect) {
        super.init(frame: CGRect(x: 0, y: 0, width: 80, height: 28))
        
        titleLabel?.font = Theme.font.text.withSize(14)
        layer.cornerRadius = 14
        layer.masksToBounds = true
        
        aiView = UIActivityIndicatorView()
        addSubview(aiView)
        aiView.snp.makeConstraints { make -> Void in
            make.center.equalToSuperview()
            make.height.equalToSuperview()
        }
        aiView.color = Theme.color.tint
        aiView.isHidden = true
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setBackgroundColor() {
        backgroundColor = followed ? Theme.color.grayBackground : Theme.textColor.green.withAlphaComponent(0.8)
    }
    
}
