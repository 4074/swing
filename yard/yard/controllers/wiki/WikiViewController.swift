//
//  WikiViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiViewController: UIViewController, UIGestureRecognizerDelegate {

    var navigationBar: UINavigationBar!
    var searchButton: UIBarButtonItem!
    var tabControl: UTabControl!
    var modes = ["分类", "名作", "作者"]
    var meta: WikiMeta?
    
    var categoryTableView: WikiCategoryTableView!
    var poemTableView: WikiPoemTableView!
    var authorTableView: WikiAuthorTableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
        loadMeta()
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
//        view.backgroundColor = Theme.color.grayBackground
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "文库")
        
        searchButton = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(self.handleSearch(sender:)))
        searchButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = searchButton
        
        tabControl = UTabControl(items: modes)
        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(32)
        }
        tabControl.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        tabControl.addTarget(self, action: #selector(self.handleSegmentedChange), for: .valueChanged)
        
        categoryTableView = WikiCategoryTableView()
        view.addSubview(categoryTableView)
        categoryTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        let group = WikiCategoryGroup(
            type: "选集", items: [
                WikiCategoryItem(title: "诗经全集", description: "最古老的诗集"),
                WikiCategoryItem(title: "诗经全集", description: "最古老的诗集"),
                WikiCategoryItem(title: "诗经全集", description: "最古老的诗集"),
                WikiCategoryItem(title: "诗经全集", description: "最古老的诗集"),
                WikiCategoryItem(title: "诗经全集", description: "最古老的诗集")
            ]
        )
        categoryTableView.data = [group]
        
        poemTableView = WikiPoemTableView()
        view.addSubview(poemTableView)
        poemTableView.snp.makeConstraints { (make) in
            make.edges.equalTo(categoryTableView)
        }
        poemTableView.isHidden = true
        
        authorTableView = WikiAuthorTableView()
        view.addSubview(authorTableView)
        authorTableView.snp.makeConstraints { (make) in
            make.edges.equalTo(categoryTableView)
        }
        authorTableView.isHidden = true
        authorTableView.didSelected = authorCellDidSelected
    }
    
    func loadMeta() {
        WikiService.loadMeta().then{ result -> Void in
            self.meta = result
            self.renderView()
        }
    }
    
    func renderView() {
        if let meta = self.meta {
            print(meta.category.count)
            print(meta.famous.count)
            print(meta.author.count)
            
            categoryTableView.data = meta.category
            poemTableView.data = meta.famous
            authorTableView.data = meta.author
        }
    }

    @objc func handleSegmentedChange() {
        let index = tabControl.selectedIndex
        categoryTableView.isHidden = index != 0
        poemTableView.isHidden = index != 1
        authorTableView.isHidden = index != 2
    }
    
    func authorCellDidSelected(_ data: WikiAuthorGroupItem, _ cell: WikiAuthorTableViewCell) {
        let controller = WikiAuthorViewController()
        controller.author = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc func handleSearch(sender: UIBarButtonItem) {
        
    }
}






