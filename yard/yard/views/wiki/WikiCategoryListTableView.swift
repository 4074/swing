//
//  WikiCategoryListTableView.swift
//  yard
//
//  Created by wen on 2018/4/3.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCategoryListTableView: UITableView {
    
    var data = [WikiCollectionGroup]() {
        didSet {
            self.reloadData()
        }
    }

    override init(frame: CGRect, style: UITableViewStyle) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.tableFooterView = UIView()
        self.register(WikiCategoryListTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.register(WikiAuthorTableViewHeader.self, forHeaderFooterViewReuseIdentifier: "Header")
        self.dataSource = self
        self.delegate = self
    }

}

extension WikiCategoryListTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data[section].items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCategoryListTableViewCell
        let item = data[indexPath.section].items[indexPath.row]
        
        cell.dataSource = item
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 28
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "Header") as! WikiAuthorTableViewHeader
        header.titleLabel.text = data[section].type
        return header
    }
}

class WikiCategoryListTableViewCell: UITableViewCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    
    var dataSource: WikiCollectionItem! {
        didSet {
            renderView()
        }
    }
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
        iconLabel = UILabel()
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(36)
            make.height.equalTo(36)
        }
        iconLabel.setCornerRadius(18)
        iconLabel.setFont(Theme.font.text.withSize(18))
        iconLabel.textAlignment = .center
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
            make.top.equalTo(iconLabel).offset(-2)
            make.trailing.equalToSuperview().inset(16)
        }
        titleLabel.setFont(Theme.font.text.withSize(16))
        titleLabel.setTextColor(Theme.textColor.black)
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.trailing.equalTo(titleLabel)
            make.bottom.equalTo(iconLabel).offset(2)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.setTextColor(Theme.textColor.darkGray)
    }
    
    func renderView() {
        titleLabel.text = dataSource.title
        descriptionLabel.text = dataSource.description
        iconLabel.text = String(dataSource.title[..<dataSource.title.index(dataSource.title.startIndex, offsetBy: 1)])
        
        let colors = WikiService.getIconColorForCollection(collection: dataSource)
        if let c = colors {
            iconLabel.layer.backgroundColor = c.light.cgColor
            iconLabel.textColor = c.dark.change(ratio: -0.2)
        }
    }
}





