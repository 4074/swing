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
    var modes = ["书籍", "分类", "作者"]
    var meta: WikiMeta?
    
    var scrollView: UIScrollView!
    var contentView: UIView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var collectionTableView: WikiCategoryTableView!
    var categoryTableView: WikiCategoryTableView!
    var authorTableView: WikiAuthorTableView!
    var modeWidth = DeviceInfo.resolution.width
    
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
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "文库")
        
        searchButton = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(self.handleSearch(sender:)))
        searchButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = searchButton
        
        tabControl = UTabControl(items: modes, itemWidth: DeviceInfo.resolution.width / CGFloat(modes.count))
        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(32)
        }
        tabControl.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        tabControl.lineView?.isHidden = true
        tabControl.addTarget(self, action: #selector(self.handleSegmentedChange), for: .valueChanged)
        
        scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: modeWidth, height: view.frame.height - Consts.height.navigationBar - Consts.height.tabBar - tabControl.frame.height))
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerY.equalTo(scrollView)
            make.width.equalTo(modeWidth * 3)
        }
        
        collectionTableView = WikiCategoryTableView()
        contentView.addSubview(collectionTableView)
        collectionTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        collectionTableView.didSelected = collectionCellDidSelected
        
        categoryTableView = WikiCategoryTableView()
        contentView.addSubview(categoryTableView)
        categoryTableView.snp.makeConstraints { (make) in
            make.leading.equalTo(collectionTableView.snp.trailing)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        categoryTableView.didSelected = collectionCellDidSelected
        
        authorTableView = WikiAuthorTableView()
        contentView.addSubview(authorTableView)
        authorTableView.snp.makeConstraints { (make) in
            make.leading.equalTo(categoryTableView.snp.trailing)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        authorTableView.didSelected = authorCellDidSelected
        
        spinView = Shaper.createSpinView(view: scrollView)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
    }
    
    func loadMeta() {
        scrollView.toggleSpinView(spinView, visible: true)
        WikiService.loadMeta().then{ result -> Void in
            self.meta = result
            self.renderView()
        }.always {
            self.scrollView.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView() {
        if let meta = self.meta {
            print(meta.collection.count)
            print(meta.category.count)
            print(meta.author.count)
            
            collectionTableView.data = meta.collection
            categoryTableView.data = meta.category
            authorTableView.data = meta.author
        }
    }

    @objc func handleSegmentedChange() {
        let index = tabControl.selectedIndex
        scrollView.setContentOffset(CGPoint(x: modeWidth * CGFloat(index), y: 0), animated: false)
    }
    
    func authorCellDidSelected(_ data: WikiAuthorGroupItem, _ cell: WikiAuthorTableViewCell) {
        let controller = WikiAuthorViewController()
        controller.author = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func collectionCellDidSelected(_ data: WikiCollectionItem, _ cell: UICollectionViewCell?) {
        let controller = WikiPoetryViewController()
        controller.collection = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func handleSearch(sender: UIBarButtonItem) {
        let controller = WikiSearchViewController()
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension WikiViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let x = scrollView.contentOffset.x
        if x <= modeWidth * 2 && x >= 0 {
            tabControl.setLinePosition(x / CGFloat(modes.count))
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let index = Int(scrollView.contentOffset.x / modeWidth)
        tabControl.selectedIndex = index
    }
}






