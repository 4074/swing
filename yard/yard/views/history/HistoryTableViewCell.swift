//
//  HistoryTableViewCell.swift
//  yard
//
//  Created by wen on 2018/9/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HistoryTableViewCell: UITableViewCell {
    
    var titleLabel: UILabel!
    var deleteButton: UIButton!
    var dataSource: String = "" {
        didSet {
            titleLabel.text = dataSource
        }
    }
    
    var didDeleted: ((_ keyword: String) -> Void)? = nil
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        Shaper.setCellSelectedView(self)
        
        titleLabel = UILabel()
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        
        deleteButton = UIButton()
        deleteButton.setTitle(String.ionicon(with: .iosClose), for: .normal)
        deleteButton.setTitleColor(Theme.textColor.darkGray, for: .normal)
        deleteButton.titleLabel?.font = UIFont.ionicon(of: 20)
        contentView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(12)
            make.width.equalTo(28)
            make.height.equalTo(28)
        }
        
        deleteButton.addTarget(self, action: #selector(self.handleDelete(sender:)), for: .touchUpInside)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc
    func handleDelete(sender: UIButton) {
        if let did = didDeleted {
            did(dataSource)
        }
    }
    
}
