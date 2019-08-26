//
//  UTitleView.swift
//  yard
//
//  Created by wen on 2018/4/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class UTitleView: UIView {
    var titleLabel: UILabel!
    var lineView: UIView!
    var lineHeight: CGFloat = 0.8 {
        didSet {
            lineView.snp.updateConstraints { (make) in
                make.height.equalTo(lineHeight)
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.content
        
        titleLabel = UILabel()
        self.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        titleLabel.setFont(Theme.font.text.withSize(16))
        titleLabel.setTextColor(Theme.textColor.tint)
        
        lineView = UIView()
        self.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(lineHeight)
        }
        lineView.backgroundColor = Theme.color.lightGrayBorder
    }
}





