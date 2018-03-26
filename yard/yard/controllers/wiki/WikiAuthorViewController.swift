//
//  WikiAuthorViewController.swift
//  yard
//
//  Created by wen on 2018/3/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiAuthorViewController: UIViewController {

    var navigationBar: UINavigationBar!
    
    var author: WikiAuthorGroupItem?
    
    var nameLabel: UILabel!
    var descriptionTitleLabel: UILabel!
    var descriptionLabel: UILabel!
    var poetryTitleLabel: UILabel!
    var tableView: WikiPoemTableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        renderView()
    }
    
    func initView() {
        view.backgroundColor = Theme.color.white
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        _ = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        
        tableView = WikiPoemTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(1)
            make.bottom.equalToSuperview()
        }
        
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        tableView.tableHeaderView = tableHeaderView
        tableView.didSelected = poetryCellDidSelected
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
        }
        nameLabel.setFont(Theme.font.text.withSize(20))
        nameLabel.setTextColor(Theme.textColor.black)
        
        descriptionTitleLabel = UILabel()
        tableHeaderView.addSubview(descriptionTitleLabel)
        descriptionTitleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(nameLabel.snp.bottom).offset(16)
        }
        descriptionTitleLabel.setFont(Theme.font.text.withSize(16))
        descriptionTitleLabel.setTextColor(Theme.textColor.darkRed)

        poetryTitleLabel = UILabel()
        tableHeaderView.addSubview(poetryTitleLabel)
        poetryTitleLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.bottom.equalToSuperview().inset(16)
        }
        poetryTitleLabel.setFont(Theme.font.text.withSize(16))
        poetryTitleLabel.setTextColor(Theme.textColor.darkRed)
        
        descriptionLabel = UILabel()
        tableHeaderView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(DeviceInfo.resolution.width - 32)
            make.top.equalTo(descriptionTitleLabel.snp.bottom).offset(8)
        }
        descriptionLabel.setFont(Theme.font.text.withSize(14))
        descriptionLabel.setTextColor(Theme.textColor.black)
        descriptionLabel.numberOfLines = 0
    }
    
    func renderView() {
        guard let author = self.author else {
            return
        }
        
        nameLabel.text = author.name
        descriptionTitleLabel.text = "简介"
        descriptionLabel.text = author.description
        
        poetryTitleLabel.text = "作品"
        
        let height = 16 + 21 + 16 + 21 + 8 + author.description.height(withConstrainedWidth: DeviceInfo.resolution.width - 32, font: descriptionLabel.font) + 16 + 21 + 16
        tableView.tableHeaderView?.frame = CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: height)
        
        loadData(author)
    }
    
    func loadData(_ author: WikiAuthorGroupItem) {
        WikiService.loadAuthorPoetry(author).then{ result -> Void in
            self.tableView.data = result
        }
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }
    
    func poetryCellDidSelected(_ data: WikiPoemSummaryItem, _ cell: WikiPoemTableViewCell) {
        let controller = WikiPoetryDetailViewController()
        controller.poetry = data
        navigationController?.pushViewController(controller, animated: true)
    }

}



