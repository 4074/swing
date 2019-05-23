//
//  WikiPoetryTableView.swift
//  yard
//
//  Created by wen on 2018/4/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import LCActionSheet

class WikiPoetryTableView: UITableView {
    
    var data = [WikiCollectionPoetryGroup]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didScroll: ((_ scrollView: UIScrollView) -> Void)?
    
    var didSelected: ((_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) -> Void)?
    var didRemove: ((_ data: WikiPoetrySummaryItem) -> Void)?
    
    var controller: UIViewController?
    var previewDelegate: UIViewControllerPreviewingDelegate?
    var editable: Bool = false
    var headerVisibleForce: Bool = false
    
    var actionSheet: LCActionSheet?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
//        self.backgroundColor = Theme.color.background
        self.tableFooterView = UIView()
        self.register(WikiPoetryTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.register(TitleTableViewHeader.self, forHeaderFooterViewReuseIdentifier: "Header")
        self.dataSource = self
        self.delegate = self
    }
    
}

extension WikiPoetryTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data[section].data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiPoetryTableViewCell
        let item = data[indexPath.section].data[indexPath.row]
        
        if let c = controller, let p = previewDelegate {
            c.registerForPreviewing(with: p, sourceView: cell)
        }
        cell.hasBottomSeparator = indexPath.row < data[indexPath.section].data.count - 1
        cell.dataSource = item
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return data.count > 1 || headerVisibleForce ? 28 : 0
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if data.count > 1 || headerVisibleForce {
            let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "Header") as! TitleTableViewHeader
            header.titleLabel.text = data[section].title
            return header
        } else {
            return nil
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let cell = tableView.cellForRow(at: indexPath) as! WikiPoetryTableViewCell
        let item = data[indexPath.section].data[indexPath.row]
        
        if let didSelected = self.didSelected {
            didSelected(item, cell)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if let did = didScroll {
            did(scrollView)
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return editable
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        if !editable {
            return nil
        }
        
        let removeAction = UITableViewRowAction(style: .normal, title: "删除") { (action, indexPath) in
            self.handleRemove(data: self.data[indexPath.section].data[indexPath.row])
        }
        removeAction.backgroundColor = Theme.color.red
        
        return [removeAction]
    }
    
    func handleRemove(data: WikiPoetrySummaryItem) {
        if actionSheet == nil {
            actionSheet = Shaper.createActionSheet(title: "确定要删除【\(data.title)】吗？", buttons: ["删除"], didSelected: {index in
                
                if index == 1 {
                    if let d = self.didRemove {
                        d(data)
                    }
                }
                
            }, color: Theme.color.red)
        }
        
        actionSheet!.show()
    }
}

class WikiPoetryTableViewCell: TableViewSeparatorCell {
    
    var titleLabel: UILabel!
    var summaryLabel: UILabel!
    var authorLabel: UILabel!
    
    var dataSource: WikiPoetrySummaryItem! {
        didSet {
            titleLabel.text = dataSource.title
            summaryLabel.text = dataSource.description
            authorLabel.text = (dataSource.dynasty.isEmpty ? "" : "[\(dataSource.dynasty)] ") + dataSource.author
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
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
            make.height.equalTo(72)
        }
        authorLabel = UILabel()
        contentView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(80)
        }
        authorLabel.font = Theme.font.text.withSize(13)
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
