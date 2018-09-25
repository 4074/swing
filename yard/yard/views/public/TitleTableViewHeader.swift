//
//  TitleTableViewHeader.swift
//  yard
//
//  Created by wen on 2018/9/21.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class TitleTableViewHeader: UITableViewHeaderFooterView {

    var titleLabel: UILabel!
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = UIColor.groupTableViewBackground
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
        }
        titleLabel.setFont(Theme.font.text.withSize(12))
        titleLabel.setTextColor(Theme.textColor.darkGray)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
