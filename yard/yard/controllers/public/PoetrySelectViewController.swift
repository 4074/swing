//
//  PoetrySelectViewController.swift
//  yard
//
//  Created by wen on 2018/8/23.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class PoetrySelectViewController: BaseViewController {

    var searchBar: UISearchBar!
    var cancelButton: UIButton!
    var tableHeaderView: UIView!
    var tableView: WikiPoetryTableView!
    var dataSource: [WikiCollectionPoetryGroup] = []
    var dataSourceHistory: [WikiCollectionPoetryGroup] = []
    
    var isDataEmpty = false
    var emptyView: EmptyView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var didSelected: ((_ data: WikiPoetrySummaryItem) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadHistory()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
    }
    
    func initView() {
        view.backgroundColor = Theme.color.white
        
        searchBar = UISearchBar()
        view.addSubview(searchBar)
        searchBar.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview().inset(52)
            make.top.equalToSuperview().inset(Consts.height.statusBar)
            make.height.equalTo(44)
        }
        searchBar.searchBarStyle = .minimal
        searchBar.setFont(Theme.font.text.withSize(14))
        searchBar.placeholder = "搜索"
        searchBar.delegate = self
        
        cancelButton = UIButton()
        view.addSubview(cancelButton)
        cancelButton.snp.makeConstraints { (make) in
            make.centerY.equalTo(searchBar)
            make.leading.equalTo(searchBar.snp.trailing).offset(4)
            make.trailing.equalToSuperview().inset(12)
        }
        cancelButton.setTitle("取消", for: .normal)
        cancelButton.setTitleColor(Theme.textColor.green, for: .normal)
        cancelButton.titleLabel?.font = Theme.font.text.withSize(14)
        cancelButton.addTarget(self, action: #selector(close), for: .touchUpInside)
        
        tableView = WikiPoetryTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(searchBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        tableView.didScroll = handleScroll
        tableView.didSelected = handleSelected
        
        emptyView = EmptyView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: EmptyView.height))
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.edges.equalTo(tableView)
        }
    }
    
    func loadHistory() {
        guard let user = AuthServive.user else {
            return
        }
        
        view.toggleSpinView(spinView, visible: true)
        MineService.loadReadHistory(uid: user.id, type: "poetry", limit: 20).then{ result -> Void in
            var list = [WikiPoetrySummaryItem]()
            
            for item in result {
                if let p = item.content as? WikiPoetrySummaryItem {
                    list.append(p)
                }
            }
            if !list.isEmpty {
                self.dataSource = [WikiCollectionPoetryGroup(title: "最近阅读", data: list)]
                self.dataSourceHistory = self.dataSource
                self.renderView(isHistory: true)
            }
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func loadData() {
        guard let keyword = searchBar.text, !keyword.isEmpty else {
            return
        }
        
        view.toggleSpinView(spinView, visible: true)
        WikiService.search(keyword: keyword).then{result -> Void in
            self.dataSource = result.poetrys.isEmpty ? [] : [WikiCollectionPoetryGroup(title: "", data: result.poetrys)]
            self.renderView()
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView(isHistory: Bool = false) {
        if !isHistory {
            isDataEmpty = dataSource.isEmpty
        } else {
            if isDataEmpty && !dataSourceHistory.isEmpty {
                isDataEmpty = false
            }
        }
        tableView.tableHeaderView = isDataEmpty ? emptyView : nil
        tableView.headerVisibleForce = isHistory
        tableView.data = dataSource
    }
    
    func toggleHistory(visible: Bool) {
        if visible {
            dataSource = dataSourceHistory
            renderView(isHistory: true)
        } else {
            dataSource = []
            renderView(isHistory: true)
        }
    }
    
    func search() {
        searchBar.resignFirstResponder()
        toggleHistory(visible: false)
        loadData()
    }
    
    func handleScroll(_ scrollView: UIScrollView) {
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
    }
    
    func handleSelected (_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) {
        if let d = didSelected {
            d(data)
        }
        close()
    }
    
    @objc
    func close() {
        dismiss(animated: true, completion: nil)
    }
}

extension PoetrySelectViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        search()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchBar.text == nil || searchBar.text!.isEmpty {
            toggleHistory(visible: true)
        }
    }
}
