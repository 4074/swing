//
//  WikiModifyViewController.swift
//  yard
//
//  Created by wen on 2018/12/25.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class WikiModifyViewController: BaseViewController {

    var addButton: UIBarButtonItem!
    var tableView: UITableView!
    var dataSource: [PoetryModify] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    var poetry: WikiPoetrySummaryItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    func initView() {
        title = "勘误记录"
        initNavigationBar()
        
        let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
        addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.green
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorColor = Theme.color.grayBorder
        tableView.register(WikiModifyTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
    }

    func loadData() {
        WikiService.loadModify(pid: poetry.id).then{ result -> Void in
            self.dataSource = result
        }
    }
    
    @objc
    func create() {
        let controller = ModifyCreateViewController()
        controller.poetry = poetry
        present(controller, animated: true, completion: nil)
    }
}

extension WikiModifyViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiModifyTableViewCell
        
        let item = dataSource[indexPath.row]
        cell.render(data: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
    
}

class WikiModifyTableViewCell: UITableViewCell {
    
    var contentLabel: UILabel!
    var statusLabel: UILabel!
    var dateLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        statusLabel = UILabel()
        contentView.addSubview(statusLabel)
        statusLabel.snp.makeConstraints { (make) in
            make.bottom.equalTo(contentView.snp.centerY).offset(-4)
            make.trailing.equalToSuperview().inset(16)
            make.width.equalTo(80)
            make.height.equalTo(32)
        }
        statusLabel.font = Theme.font.text.withSize(14)
        statusLabel.textAlignment = .center
        statusLabel.text = "未处理"
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.centerX.equalTo(statusLabel)
            make.top.equalTo(statusLabel.snp.bottom).offset(8)
        }
        dateLabel.font = UIFont.ionicon(of: 12)
        dateLabel.text = String.ionicon(with: .iosCalendarOutline)
        dateLabel.textColor = Theme.textColor.lightGray
        
        contentLabel = UILabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
            make.trailing.equalTo(statusLabel.snp.leading).offset(-16)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 2
    }
    
    func render(data: PoetryModify) {
        statusLabel.text = data.status
        contentLabel.text = data.content
    }
}
