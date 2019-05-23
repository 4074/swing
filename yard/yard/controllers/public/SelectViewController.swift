//
//  SelectViewController.swift
//  yard
//
//  Created by wen on 2018/9/16.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class SelectViewController: BaseViewController {

    var tableView: SelectTableView!
    var dataSource: [(title: String, data: [String])] = []
    var selected: String?
    var didSelect: ((String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    func initView() {
        initNavigationBar()
        
        tableView = SelectTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.selected = selected
        tableView.data = dataSource
        tableView.didSelect = {result in
            self.navigationController?.popViewController(animated: true)
            self.didSelect?(result)
        }
    }

}

class SelectTableView: UITableView {
    
    var data: [(title: String, data: [String])] = [] {
        didSet {
            render()
        }
    }
    var selected: String?
    var didSelect: ((String) -> Void)?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.background
        register(SelectTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableFooterView = UIView()
        dataSource = self
        delegate = self
    }
    
    func render() {
        reloadData()
    }
}

extension SelectTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data[section].data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! SelectTableViewCell

        cell.titleLabel.text = data[indexPath.section].data[indexPath.row]
        cell.checkLabel.isHidden = selected != data[indexPath.section].data[indexPath.row]
        cell.hasBottomSeparator = indexPath.row < data[indexPath.section].data.count - 1
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selected = data[indexPath.section].data[indexPath.row]
        tableView.reloadData()
        didSelect?(selected!)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return data[section].title.isEmpty ? 12 : 28
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
}

class SelectTableViewCell: TableViewSeparatorCell {
    
    var titleLabel: UILabel!
    var checkLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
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
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        
        checkLabel = UILabel()
        contentView.addSubview(checkLabel)
        checkLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(24)
        }
        checkLabel.font = UIFont.ionicon(of: 28)
        checkLabel.textColor = Theme.textColor.tint
        checkLabel.text = String.ionicon(with: .iosCheckmark)
    }
    
}
