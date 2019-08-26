//
//  GroupSelectTableView.swift
//  yard
//
//  Created by wen on 2018/9/21.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class GroupSelectTableView: UITableView {
    
    var titles: [String] = []
    var data: [LocationGroup] = [] {
        didSet {
            reloadData()
        }
    }
    var controller: UIViewController?
    var didSelect: (([LocationItem]) -> Void)?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        tableFooterView = UIView()
        backgroundColor = UIColor.groupTableViewBackground
        register(GroupSelectTableViewCell.self, forCellReuseIdentifier: "Cell")
        register(TitleTableViewHeader.self, forHeaderFooterViewReuseIdentifier: "Header")
        dataSource = self
        delegate = self
    }
}

extension GroupSelectTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data[section].data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! GroupSelectTableViewCell
        let item = data[indexPath.section].data[indexPath.row]
        cell.hasBottomSeparator = indexPath.row < data[indexPath.section].data.count - 1
        cell.render(data: item)
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "Header") as! TitleTableViewHeader
        header.titleLabel.text = data[section].letter
        return header
    }
    
    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        var titles = [String]()
        for item in data {
            titles.append(item.letter)
        }
        return titles
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = data[indexPath.section].data[indexPath.row]
        if item.children.count > 0 {
            let next = GroupSelectViewController()
            next.dataSource = item.children
            next.titles = titles
            next.didSelect = { r in
                var a = r
                a.insert(item, at: 0)
                self.didSelect?(a)
            }
            controller?.navigationController?.pushViewController(next, animated: true)
        } else {
            didSelect?([item])
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 28
    }
}

class GroupSelectTableViewCell: TableViewSeparatorCell {
    
    var titleLabel: UILabel!
    var arrowLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setTableViewCell(self)
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.b1
        
        arrowLabel = UILabel()
        contentView.addSubview(arrowLabel)
        arrowLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        arrowLabel.textColor = Theme.textColor.w2
        arrowLabel.setIcon(icon: .ionicons(.iosArrowRight), iconSize: 16, color: Theme.textColor.b2)
    }
    
    func render(data: LocationItem) {
        titleLabel.text = data.name
        arrowLabel.isHidden = data.children.count == 0
    }
}
