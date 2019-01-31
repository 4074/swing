//
//  LogoView.swift
//  yard
//
//  Created by wen on 2019/1/31.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class LogoView: UIView {

    var logoColor: UIColor = Theme.color.white.withAlphaComponent(0.2)
    var logoLabelColor: UIColor = Theme.textColor.white.withAlphaComponent(0.8)
    var titleColor: UIColor = Theme.textColor.white
    
    override init(frame: CGRect) {
        super.init(frame: CGRect(x: frame.minX, y: frame.minY, width: 48, height: 24))
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render() {
        let logoView = UIView()
        addSubview(logoView)
        logoView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.equalTo(16)
            make.height.equalTo(16)
        }
        logoView.backgroundColor = logoColor
        logoView.layer.cornerRadius = 4
        logoView.layer.masksToBounds = true
        
        let logoLabel = UILabel()
        logoView.addSubview(logoLabel)
        logoLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(1)
        }
        logoLabel.font = Theme.font.logo.withSize(10)
        logoLabel.textColor = logoLabelColor
        logoLabel.text = "芸"
        
        let titleLabel = UILabel()
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalTo(logoView.snp.trailing).offset(4)
        }
        titleLabel.font = Theme.font.medium.withSize(12)
        titleLabel.textColor = titleColor
        titleLabel.text = "诗芸"
    }
    
}
