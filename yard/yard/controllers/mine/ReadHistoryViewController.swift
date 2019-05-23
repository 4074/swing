//
//  ReadHistoryViewController.swift
//  yard
//
//  Created by wen on 2018/8/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class ReadHistoryViewController: BaseViewController {
    
    var tableView: UITableView!
    
    var dataSource: [ReadHistoryItem] = []
    var color: UIColor = Theme.color.yixinList.purple.dark
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "最近阅读"
        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.register(ReadHistoryTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }

    func loadData() {
        guard let user = AuthServive.user else {
            return
        }
        view.showLoadingView()
        MineService.loadReadHistory(uid: user.id).map{ result -> Void in
            self.dataSource = result
            self.tableView.reloadData()
            
            if result.isEmpty {
                self.view.showEmptyView()
            }
            
            }.catch{ error in
                self.view.showErrorView(error: error, retry: {
                    self.loadData()
                })
            }.finally {
                self.view.hideLoadingView()
        }
    }
}

extension ReadHistoryViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ReadHistoryTableViewCell
        let item = dataSource[indexPath.row]
        
        cell.render(data: item)
        
        
//        let fontName = Theme.fontNames[indexPath.row % Theme.fontNames.count]
//        print(fontName)
//        cell.titleLabel.text = cell.titleLabel.text! + " " + fontName
//        cell.titleLabel.font = UIFont(name: fontName, size: 14)
//
 
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = dataSource[indexPath.row]
        if let poetry = item.content as? WikiPoetrySummaryItem {
            let controller = WikiPoetryDetailViewController()
            controller.poetry = poetry
            navigationController?.pushViewController(controller, animated: true)
        }
    }
}

class ReadHistoryTableViewCell: UITableViewCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var dataSource: ReadHistoryItem?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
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
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(30)
            make.height.equalTo(30)
        }
        iconLabel.font = UIFont.ionicon(of: 18)
        iconLabel.textColor = Theme.textColor.white
        iconLabel.layer.cornerRadius = 4
        iconLabel.layer.masksToBounds = true
        iconLabel.textAlignment = .center
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(8)
            make.top.equalTo(iconLabel).offset(-2)
            make.trailing.equalToSuperview().inset(16)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.bottom.equalTo(iconLabel).offset(2)
            make.trailing.equalToSuperview().inset(16)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.textColor = Theme.textColor.gray
    }
    
    func render(data: ReadHistoryItem) {
        titleLabel.text = data.title
        descriptionLabel.text = data.description
        dataSource = data
        
        switch data.type {
        case .poetry:
            iconLabel.text = String.ionicon(with: .iosBook)
        default:
            break
        }
        
        setIconColor()
    }
    
    func setIconColor() {
        if let data = dataSource {
            switch data.type {
            case .poetry:
                iconLabel.backgroundColor = Theme.color.yixinList.purple.dark.to(target: .black, ratio: 0.4)
            default:
                break
            }
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        setIconColor()
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        setIconColor()
    }
}
