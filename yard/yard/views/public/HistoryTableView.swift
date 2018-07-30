//
//  KeywordHistoryTableView.swift
//  yard
//
//  Created by wen on 2018/4/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HistoryTableView: UITableView {

    var data = [String]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didSelected: ((_ keyword: String) -> Void)?
    var didDeleted: ((_ keyword: String) -> Void)?
    var didScroll: ((_ scrollView: UIScrollView) -> Void)?
    
    override init(frame: CGRect, style: UITableViewStyle) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.tableFooterView = UIView()
        self.register(HistoryTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.dataSource = self
        self.delegate = self
    }
}

extension HistoryTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! HistoryTableViewCell
        let item = data[indexPath.row]
        
        cell.dataSource = item
        cell.didDeleted = didDeleted
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = WikiAuthorTableViewHeader()
        header.titleLabel.text = "搜索历史"
        return header
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = data[indexPath.row]
        if let did = didSelected {
            did(item)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if let did = didScroll {
            did(scrollView)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 36
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 28
    }
}

class HistoryTableViewCell: UITableViewCell {
    
    var titleLabel: UILabel!
    var deleteButton: UIButton!
    var dataSource: String = "" {
        didSet {
            titleLabel.text = dataSource
        }
    }
    
    var didDeleted: ((_ keyword: String) -> Void)? = nil
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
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
        deleteButton.setTitle(String.ionicon(with: .iosCloseEmpty), for: .normal)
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



