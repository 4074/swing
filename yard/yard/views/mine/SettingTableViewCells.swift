//
//  SettingTableViewCells.swift
//  yard
//
//  Created by wen on 2018/7/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class SettingTableViewDefaultCell: TableViewSeparatorCell {
    
    var titleLabel: UILabel!
    var arrowLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.selectedBackgroundView = UIView()
        self.selectedBackgroundView?.backgroundColor = Theme.color.grayBackgroundCellSelected
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        titleLabel.setFont(14)
        titleLabel.setTextColor(Theme.textColor.black)
        
        arrowLabel = UILabel()
        contentView.addSubview(arrowLabel)
        arrowLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        arrowLabel.textColor = Theme.textColor.extraLightGray
        arrowLabel.setIcon(icon: .ionicons(.iosArrowRight), iconSize: 16)
    }
}

class SettingTableViewTipsCell: TableViewSeparatorCell {
    
    var titleLabel: UILabel!
    var tipsLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.selectedBackgroundView = UIView()
        self.selectedBackgroundView?.backgroundColor = Theme.color.grayBackgroundCellSelected
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-10)
            make.leading.equalToSuperview().inset(16)
        }
        titleLabel.setFont(14)
        titleLabel.setTextColor(Theme.textColor.black)
        
        tipsLabel = UILabel()
        contentView.addSubview(tipsLabel)
        tipsLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(10)
            make.leading.equalToSuperview().inset(16)
        }
        tipsLabel.setFont(10)
        tipsLabel.setTextColor(Theme.textColor.gray)
    }
}

class SettingTableViewSwitchCell: SettingTableViewTipsCell {
    
    var switchView: UISwitch!
    
    override func initView() {
        super.initView()
        
        self.selectedBackgroundView = UIView()
        
        switchView = UISwitch()
        contentView.addSubview(switchView)
        switchView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
    }
}

class SettingTableViewLogoutCell: TableViewSeparatorCell {
    var titleLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.selectedBackgroundView = UIView()
        self.selectedBackgroundView?.backgroundColor = Theme.color.grayBackgroundCellSelected
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        titleLabel.setFont(14)
        titleLabel.setTextColor(Theme.textColor.red)
    }
}
