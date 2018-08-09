//
//  WikiAuthorTableView.swift
//  yard
//
//  Created by wen on 2018/3/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiAuthorTableView: UITableView {

    var data = [WikiAuthorGroup]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didSelected: ((_ data: WikiAuthorGroupItem, _ cell: WikiAuthorTableViewCell) -> Void)?
    
    override init(frame: CGRect, style: UITableViewStyle) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.grayBackground
        self.tableFooterView = UIView()
        self.register(WikiAuthorTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.register(WikiAuthorTableViewHeader.self, forHeaderFooterViewReuseIdentifier: "Header")
        self.dataSource = self
        self.delegate = self
    }

}

extension WikiAuthorTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data[section].authors.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiAuthorTableViewCell
        let item = data[indexPath.section].authors[indexPath.row]
        
        cell.dataSource = item
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "Header") as! WikiAuthorTableViewHeader
        header.titleLabel.text = data[section].letter.uppercased()
        return header
    }
    
    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        var titles = [String]()
        for item in data {
            titles.append(item.letter.uppercased())
        }
        return titles
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath) as! WikiAuthorTableViewCell
        let item = data[indexPath.section].authors[indexPath.row]
        
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let didSelected = self.didSelected {
            didSelected(item, cell)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 28
    }
}

class WikiAuthorTableViewCell: UITableViewCell {
    
    var titleLabel: UILabel!
    var summaryLabel: UILabel!
    
    var dataSource: WikiAuthorGroupItem! {
        didSet {
            titleLabel.text = dataSource.name
            summaryLabel.text = dataSource.sentence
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
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
        }
        titleLabel.setFont(Theme.font.text.withSize(16))
        titleLabel.setTextColor(Theme.textColor.black)
        
        summaryLabel = UILabel()
        contentView.addSubview(summaryLabel)
        summaryLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.trailing.equalTo(titleLabel)
            make.bottom.equalToSuperview().inset(16)
        }
        summaryLabel.font = Theme.font.text.withSize(12)
        summaryLabel.setTextColor(Theme.textColor.gray)
    }
}

class WikiAuthorTableViewHeader: UITableViewHeaderFooterView {
    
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



