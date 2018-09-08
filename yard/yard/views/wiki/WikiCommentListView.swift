//
//  WikiCommentView.swift
//  yard
//
//  Created by wen on 2018/8/4.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCommentListView: UIView {

    var lineView: UIView!
    var tableView: TouchThroughTableView!
    var dataSource: [Comment] = [] {
        didSet {
            lineView.isHidden = dataSource.isEmpty
            tableView.reloadData()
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
        lineView = UIView()
        self.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.grayBorder
        lineView.isHidden = true
        
        tableView = TouchThroughTableView()
        self.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        tableView.tableFooterView = UIView()
        tableView.register(WikiCommentTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 64, bottom: 0, right: 16)
        tableView.separatorColor = Theme.color.grayBorder
        tableView.isScrollEnabled = false
        
        self.bringSubview(toFront: lineView)
    }

    func getHeight() -> CGFloat {
        var height: CGFloat = 0
        for item in dataSource {
            height += WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: item)
        }
        return height
    }
}

extension WikiCommentListView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCommentTableViewCell
        let comment = dataSource[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row == dataSource.count - 1 ? false : true
        cell.renderView(dataSource: comment)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let comment = dataSource[indexPath.row]
        let height = WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: comment)
        
        return height
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}
