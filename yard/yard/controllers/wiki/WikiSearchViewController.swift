//
//  WikiSearchViewController.swift
//  yard
//
//  Created by wen on 2018/4/19.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiSearchViewController: UIViewController {

    var searchBar: UISearchBar!
    var cancelButton: UIButton!
    var tableView: UITableView!
    var dataSource: (authors: [WikiAuthorGroupItem], poetrys: [WikiPoetrySummaryItem]) = ([], [])
    var isDataEmpty = false
    var emptyView: EmptyView!
    
    var appeared = false
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var historyTableView: HistoryTableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !appeared {
            appeared = true
            searchBar.becomeFirstResponder()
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
        cancelButton.addTarget(self, action: #selector(self.goBack), for: .touchUpInside)
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(searchBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.register(WikiAuthorTableViewCell.self, forCellReuseIdentifier: "Author")
        tableView.register(WikiPoetryTableViewCell.self, forCellReuseIdentifier: "Poetry")
        tableView.register(WikiAuthorTableViewHeader.self, forHeaderFooterViewReuseIdentifier: "Header")
        tableView.dataSource = self
        tableView.delegate = self
        
        emptyView = EmptyView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: EmptyView.height))
        
        historyTableView = HistoryTableView()
        view.addSubview(historyTableView)
        historyTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(searchBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        historyTableView.isHidden = true
        historyTableView.didSelected = handleHistoryDidSelected
        historyTableView.didDeleted = handleHistoryDidDeleted
        historyTableView.didScroll = scrollViewDidScroll
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.edges.equalTo(tableView)
        }
    }
    
    func renderView() {
        isDataEmpty = dataSource.authors.isEmpty && dataSource.poetrys.isEmpty
        tableView.tableHeaderView = isDataEmpty ? emptyView : nil
        tableView.reloadData()
    }
    
    func loadData() {
        guard let keyword = searchBar.text, !keyword.isEmpty else {
            return
        }
        
        pushHistory(keyword)
        
        view.toggleSpinView(spinView, visible: true)
        WikiService.search(keyword: keyword).then{result -> Void in
            self.dataSource = result
            self.renderView()
        }.always {
            self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func search() {
        searchBar.resignFirstResponder()
        toggleHistory(visible: false)
        loadData()
    }
    
    func pushHistory(_ keyword: String) {
        Store.wiki.search.insertKeyword(keyword)
    }
    
    func toggleHistory(visible: Bool) {
        if visible {
            let keyword = Store.wiki.search.getKeyword()
            if !keyword.isEmpty {
                historyTableView.isHidden = false
                historyTableView.data = keyword
            }
        } else {
            historyTableView.isHidden = !visible
        }
    }
    
    func handleHistoryDidSelected(_ keyword: String) {
        searchBar.text = keyword
        search()
    }
    
    func handleHistoryDidDeleted(_ keyword: String) {
        Store.wiki.search.removeKeyword(keyword)
        historyTableView.data = Store.wiki.search.getKeyword()
    }
    
    @objc
    func goBack() {
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
        navigationController?.popViewController(animated: true)
    }
}

extension WikiSearchViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        search()
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        if searchBar.text == nil || searchBar.text!.isEmpty {
            toggleHistory(visible: true)
        }
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchBar.text == nil || searchBar.text!.isEmpty {
            toggleHistory(visible: true)
        }
    }
}

extension WikiSearchViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        var number = 0
        if !dataSource.authors.isEmpty {
            number += 1
        }
        if !dataSource.poetrys.isEmpty {
            number += 1
        }
        
        return number
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 && !dataSource.authors.isEmpty {
            return dataSource.authors.count
        } else {
            return dataSource.poetrys.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 && !dataSource.authors.isEmpty {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Author", for: indexPath) as! WikiAuthorTableViewCell
            let item = dataSource.authors[indexPath.row]
            cell.dataSource = item
            
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Poetry", for: indexPath) as! WikiPoetryTableViewCell
            let item = dataSource.poetrys[indexPath.row]
            cell.dataSource = item
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 0 && !dataSource.authors.isEmpty {
            let controller = WikiAuthorViewController()
            let item = dataSource.authors[indexPath.row]
            controller.author = item
            navigationController?.pushViewController(controller, animated: true)
        } else {
            let controller = WikiPoetryDetailViewController()
            let item = dataSource.poetrys[indexPath.row]
            controller.poetry = item
            navigationController?.pushViewController(controller, animated: true)
        }
        
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "Header") as! WikiAuthorTableViewHeader
        if section == 0 && !dataSource.authors.isEmpty {
            header.titleLabel.text = "作者"
        } else {
            header.titleLabel.text = "作品"
        }
        
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 28
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
    }
}






