//
//  HomeCardView.swift
//  yard
//
//  Created by wen on 2018/3/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeCardView: UIView {

    var contentView: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.white
        self.layer.shadowColor = Theme.color.darkBorder.cgColor
        self.layer.shadowRadius = 12
        self.layer.shadowOpacity = 0.4
        
        self.layer.roundCornersWithShadow(radius: 8)
        
        contentView = UIView()
        self.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        contentView.layer.cornerRadius = 8
        contentView.layer.masksToBounds = true
    }

}
