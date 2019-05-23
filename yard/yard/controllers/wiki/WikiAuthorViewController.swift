//
//  WikiAuthorViewController.swift
//  yard
//
//  Created by wen on 2018/3/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiAuthorViewController: BaseViewController {
    
    var author: WikiAuthorGroupItem?
    var dataSource = [WikiCollectionPoetryGroup]()
    
    var nameView: UIView!
    var nameLabel: UILabel!
    var countLabel: UILabel!
    var descriptionTitleLabel: UTitleView!
    var descriptionLabel: UILabel!
//    var poetryTitleSplitView: UIView!
    var poetryTitleLabel: UTitleView!
    var tableView: WikiPoetryTableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        if let a = author {
            loadData(a)
        }
    }
    
    func initView() {
        view.backgroundColor = Theme.color.white
        initNavigationBar()
        
        tableView = WikiPoetryTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(1)
            make.bottom.equalToSuperview()
        }
        
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        tableHeaderView.backgroundColor = Theme.color.white
        tableView.tableHeaderView = tableHeaderView
        tableView.didScroll = scrollViewDidScroll
        tableView.didSelected = poetryCellDidSelected
        tableView.controller = self
        tableView.previewDelegate = self
        
        nameView = UIView()
        tableHeaderView.addSubview(nameView)
        nameView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(32)
        }
        nameView.backgroundColor = Theme.color.white
        
        nameLabel = UILabel()
        nameView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
        }
        nameLabel.setFont(Theme.font.text.withSize(24))
        nameLabel.setTextColor(Theme.textColor.black)
        
        countLabel = UILabel()
        nameView.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
        }
        countLabel.setFont(Theme.font.text.withSize(14))
        countLabel.setTextColor(Theme.textColor.black)
        
        descriptionTitleLabel = UTitleView()
        tableHeaderView.addSubview(descriptionTitleLabel)
        descriptionTitleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(nameView.snp.bottom).offset(12)
            make.height.equalTo(24)
        }
        descriptionTitleLabel.lineView.isHidden = true
        
//        poetryTitleSplitView = UIView()
//        tableHeaderView.addSubview(poetryTitleSplitView)
//        poetryTitleSplitView.snp.makeConstraints { (make) in
//            make.leading.equalToSuperview()
//            make.trailing.equalToSuperview()
//            make.bottom.equalToSuperview()
//            make.height.equalTo(12)
//        }
//        poetryTitleSplitView.backgroundColor = tableView.backgroundColor
        
        poetryTitleLabel = UTitleView()
        tableHeaderView.addSubview(poetryTitleLabel)
        poetryTitleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(4)
            make.height.equalTo(24)
        }
        poetryTitleLabel.lineView.isHidden = true
        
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
        descriptionLabel.backgroundColor = Theme.color.white
    }
    
    func renderView() {
        guard let author = self.author else {
            return
        }
        
        nameLabel.text = author.name
        countLabel.text = "\(author.count)篇诗词"
        descriptionTitleLabel.titleLabel.text = "简介"
        descriptionLabel.text = author.description
        
        poetryTitleLabel.titleLabel.text = "作品"
        
        var height: CGFloat = 16 + 32 + 12 + 24 + 8
        let w = DeviceInfo.resolution.width - 32
        height += author.description.height(withConstrainedWidth: w, font: descriptionLabel.font)
        height += 16 + 24 + 4
        tableView.tableHeaderView?.frame = CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: height)
    }
    
    func loadData(_ author: WikiAuthorGroupItem) {
        WikiService.loadAuthorPoetry(author).map{ result -> Void in
            self.dataSource = [WikiCollectionPoetryGroup(title: "", data: result.list)]
            self.author = result.author
            self.renderView()
            self.tableView.data = self.dataSource
        }
    }
    
    func poetryCellDidSelected(_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) {
        let controller = WikiPoetryDetailViewController()
        controller.poetry = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        
        let title = y > 80 ? author?.name : ""
        if navigationBar.topItem?.title != title {
            navigationBar.topItem?.title = title
        }
        
//        let opacity: Float = y > 80 ? 0 : 1
//        nameView.layer.opacity = opacity
    }

}

extension WikiAuthorViewController: UIViewControllerPreviewingDelegate {
    
    func previewingContext(_ previewingContext: UIViewControllerPreviewing, commit viewControllerToCommit: UIViewController) {
        navigationController?.pushViewController(viewControllerToCommit, animated: true)
    }
    
    func previewingContext(_ previewingContext: UIViewControllerPreviewing, viewControllerForLocation location: CGPoint) -> UIViewController? {
        if let indexPath = self.tableView.indexPath(for: previewingContext.sourceView as! UITableViewCell) {
            let controller = WikiPoetryDetailViewController()
            controller.poetry = dataSource[indexPath.section].data[indexPath.row]
            return controller
        }
        
        return nil
    }
}







