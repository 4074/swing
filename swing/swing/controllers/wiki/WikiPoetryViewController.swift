//
//  WikiPoetryViewController.swift
//  yard
//
//  Created by wen on 2018/4/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryViewController: UIViewController {

    var collection: WikiCollectionItem!
    var dataSource = [WikiCollectionPoetryGroup]()
    
    var navigationBar: UINavigationBar!
    var tableView: WikiPoetryTableView!
    var titleLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }

    func initView() {
        view.backgroundColor = Theme.color.content
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        _ = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        
        tableView = WikiPoetryTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.didSelected = poetryCellDidSelected
        tableView.didScroll = poetryTableViewDidScroll
        tableView.controller = self
        tableView.previewDelegate = self
        
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 90))
        tableHeaderView.backgroundColor = Theme.color.content
        
        titleLabel = UILabel()
        tableHeaderView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(16)
        }
        titleLabel.setFont(Theme.font.text.withSize(24))
        titleLabel.setTextColor(Theme.textColor.b1)
        titleLabel.text = "「 \(collection.title) 」"
        
        let descriptionLabel = UILabel()
        tableHeaderView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        descriptionLabel.setFont(Theme.font.text.withSize(12))
        descriptionLabel.setTextColor(Theme.textColor.b2)
        descriptionLabel.text = collection.description
        
        tableView.tableHeaderView = tableHeaderView
        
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
        view.showLoadingView(cover: tableView)
        WikiService.loadCollectionPoetry(collection: collection).map{ result -> Void in
            self.dataSource = result
            self.renderView()
            }.catch{ error in
                self.view.showErrorView(error: error, retry: {
                    self.loadData()
                })
            }.finally {
                self.view.hideLoadingView()
        }
    }
    
    func renderView() {
        tableView.data = dataSource
    }
    
    func poetryCellDidSelected(_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) {
        let controller = WikiPoetryDetailViewController()
        controller.poetry = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func poetryTableViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        
        let title = y > 24 ? collection.title : ""
        if navigationBar.topItem?.title != title {
            navigationBar.topItem?.title = title
        }
        
        let opacity: Float = y > 24 ? 0 : 1
        titleLabel.layer.opacity = opacity
    }
    
    @objc
    func goBack() {
        navigationController?.popViewController(animated: true)
    }
}

extension WikiPoetryViewController: UIViewControllerPreviewingDelegate {
    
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




