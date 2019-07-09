//
//  WikiViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiViewController: BaseViewController, UIGestureRecognizerDelegate {

    var searchButton: UIBarButtonItem!
    var tabControl: UTabControl!
    var meta: WikiMeta?
    var metaLoading: Bool = false
    
    var scrollView: UIScrollView!
    var contentView: UIView!
    
    var collectionTableView: WikiCategoryTableView!
    var categoryTableView: WikiCategoryTableView!
    var authorTableView: WikiAuthorTableView!
    var modeWidth = DeviceInfo.resolution.width
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initNavigationBar(title: "", withBack: false)
        
        searchButton = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(self.handleSearch(sender:)))
        searchButton.tintColor = Theme.textColor.b2
        navigationBar.topItem?.rightBarButtonItem = searchButton
        
        loadMeta()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        if !metaLoading && meta == nil {
//            loadMeta()
//        }
    }
    
    override func renderTheme() {
        super.renderTheme()
        tabControl.renderActive()
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
        guard let meta = self.meta else {
            return
        }
        let modes: [String] = meta.group.map { (item) -> String in
            return item.title
        }
        tabControl = UTabControl(items: modes, itemWidth: 180 / CGFloat(modes.count))
        tabControl.frame = CGRect(x: 0, y: 0, width: 180, height: 32)
        navigationBar.topItem?.titleView = tabControl
        
//        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.width.equalTo(180)
            make.height.equalTo(32)
            make.bottom.equalToSuperview()
        }
        tabControl.lineView?.isHidden = true
        tabControl.addTarget(self, action: #selector(self.handleSegmentedChange), for: .valueChanged)
        
        scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: modeWidth, height: view.frame.height - Consts.height.navigationBar - Consts.height.tabBar - tabControl.frame.height))
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        scrollView.backgroundColor = Theme.color.background
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerY.equalTo(scrollView)
            make.width.equalTo(modeWidth * 3)
        }
        
        categoryTableView = WikiCategoryTableView()
        contentView.addSubview(categoryTableView)
        categoryTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        categoryTableView.didSelected = collectionCellDidSelected
        
        collectionTableView = WikiCategoryTableView()
        contentView.addSubview(collectionTableView)
        collectionTableView.snp.makeConstraints { (make) in
            make.leading.equalTo(categoryTableView.snp.trailing)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        collectionTableView.didSelected = collectionCellDidSelected
        
        authorTableView = WikiAuthorTableView()
        contentView.addSubview(authorTableView)
        authorTableView.snp.makeConstraints { (make) in
            make.leading.equalTo(collectionTableView.snp.trailing)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(modeWidth)
        }
        authorTableView.didSelected = authorCellDidSelected
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
    }
    
    func toggleSpin(visible: Bool) {
        if visible {
            view.showLoadingView()
        } else {
            view.hideLoadingView()
        }
    }
    
    func loadMeta() {
        metaLoading = true
        view.showLoadingView()
        WikiService.loadMeta().map{ result -> Void in
            self.meta = result
            self.initView()
            self.loadData()
            }.catch{ error in
                self.view.showErrorView(error: error, retry: {
                    self.loadMeta()
                })
            }.finally {
                self.metaLoading = false
                self.view.hideLoadingView()
        }
    }
    
    func loadData() {
        guard let meta = self.meta else {
            return
        }
        let key = meta.group[tabControl.selectedIndex].key
        if key == "author" {
            if authorTableView.data.isEmpty {
                toggleSpin(visible: true)
                WikiService.loadAuthorGroup().map{ result -> Void in
                    self.authorTableView.data = result
                    }.catch{ error in
                        
                    }.finally {
                        self.toggleSpin(visible: false)
                }
            }
            
        } else if key == "collection" {
            if collectionTableView.data.isEmpty {
                toggleSpin(visible: true)
                WikiService.loadGroup(type: key).map{ result -> Void in
                    self.collectionTableView.data = result
                    }.catch{ error in
                        
                    }.finally {
                   self.toggleSpin(visible: false)
                }
            }
        } else if key == "category" {
            if categoryTableView.data.isEmpty {
                toggleSpin(visible: true)
                WikiService.loadGroup(type: key).map{ result -> Void in
                    self.categoryTableView.data = result
                    }.catch{ error in
                        
                    }.finally {
                    self.toggleSpin(visible: false)
                }
            }
        }
    }

    @objc func handleSegmentedChange() {
        let index = tabControl.selectedIndex
        loadData()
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
        guard let meta = meta else {
            return
        }
        let x = scrollView.contentOffset.x
        if x <= modeWidth * 2 && x >= 0 {
            tabControl.setLinePosition(x * (tabControl.frame.width/view.frame.width) / CGFloat(meta.group.count))
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let index = Int(scrollView.contentOffset.x / modeWidth)
        tabControl.selectedIndex = index
        loadData()
    }
}
