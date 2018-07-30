//
//  EmptyTableViewCell.swift
//  yard
//
//  Created by wen on 2018/4/19.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class EmptyView: UIView {

    static let height: CGFloat = 120
    
    var titleLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func initView() {
        titleLabel = UILabel()
        self.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.darkGray
        titleLabel.text = "无数据～"
    }

}



