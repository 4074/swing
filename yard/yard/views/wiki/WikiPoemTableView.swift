//
//  WikiPoemTableView.swift
//  yard
//
//  Created by wen on 2018/3/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoemTableView: UITableView {

    var data = [WikiPoetrySummaryItem]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didScroll: ((_ scrollView: UIScrollView) -> Void)?
    
    var didSelected: ((_ data: WikiPoetrySummaryItem, _ cell: WikiPoemTableViewCell) -> Void)?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.background
        self.tableFooterView = UIView()
        self.register(WikiPoemTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.dataSource = self
        self.delegate = self
    }

}

extension WikiPoemTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiPoemTableViewCell
        let item = data[indexPath.row]
        
        cell.dataSource = item
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath) as! WikiPoemTableViewCell
        let item = data[indexPath.row]
        
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let didSelected = self.didSelected {
            didSelected(item, cell)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if let did = didScroll {
            did(scrollView)
        }
    }
}

class WikiPoemTableViewCell: UITableViewCell {
    
    var titleLabel: UILabel!
    var summaryLabel: UILabel!
    var authorLabel: UILabel!
    
    var dataSource: WikiPoetrySummaryItem! {
        didSet {
            titleLabel.text = dataSource.title
            summaryLabel.text = dataSource.description
            authorLabel.text = (dataSource.dynasty.isEmpty ? "" : "[\(dataSource.dynasty)]") + dataSource.author
        }
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        authorLabel = UILabel()
        contentView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(80)
        }
        authorLabel.font = Theme.font.text.withSize(14)
        authorLabel.setTextColor(Theme.textColor.gray)
        authorLabel.textAlignment = .right
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.trailing.equalTo(authorLabel.snp.leading).offset(-16)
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





