//
//  FavoriteFollowViewController.swift
//  yard
//
//  Created by wen on 2018/8/11.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteFollowViewController: BaseViewController, UIGestureRecognizerDelegate {
    
    var searchBar: UISearchBar!
    var tableView: TouchThroughTableView!
    var dataSource: [FavoriteItem] = []
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var footerView: TableLoadingFooterView!
    var isLoading: Bool = false
    var noMore: Bool = false
    
    var dataKeyword: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self

        initView()
        loadData()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
        initNavigationBar(title: "公共诗单", withBack: false)
        _ = Shaper.addCloseButton(navigationBar, action: #selector(close))
        
        searchBar = UISearchBar()
        view.addSubview(searchBar)
        searchBar.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(44)
        }
        searchBar.searchBarStyle = .minimal
        searchBar.setFont(Theme.font.text.withSize(14))
        searchBar.placeholder = "搜索"
        searchBar.delegate = self
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(searchBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.register(FavoriteLFollowTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        footerView = TableLoadingFooterView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        tableView.tableFooterView = footerView
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView)
        }
    }

    func loadData(offset: Int = 0) {
        guard let user = AuthServive.user, isLoading == false else {
            return
        }
        if offset == 0 {
            noMore = false
            view.toggleSpinView(spinView, visible: true)
        }
        isLoading = true
        dataKeyword = searchBar.text ?? ""
        MineService.loadFavoriteFollowList(uid: user.id, keyword: dataKeyword, offset: offset).then{ result -> Void in
            self.isLoading = false
            if offset != 0 {
                self.noMore = result.isEmpty
                self.dataSource += result
            } else {
                self.dataSource = result
            }
            
            self.tableView.reloadData()
        }.always {
            self.isLoading = false
            if offset == 0 {
                self.view.toggleSpinView(self.spinView, visible: false)
            }
        }
    }
    
    func handleDidChange(_ data: FavoriteItem, _ isRemove: Bool) {
        if let index = dataSource.firstIndex(where: { (item) -> Bool in
            return item.id == data.id
        }) {
            dataSource[index] = data
            tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
        }
    }
    
    @objc
    func follow(sender: FollowButton) {
        guard let user = AuthServive.user else {
            return
        }
        let index = sender.tag
        let favorite = dataSource[index]
        
        sender.loading = true
        MineService.followFavorite(uid: user.id, id: favorite.id, follow: !isFollow(favorite: favorite)).then { result -> Void in
            self.dataSource[index] = result
            sender.loading = false
            self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
        }.always {
            
        }
    }
    
    func isFollow(favorite: FavoriteItem) -> Bool {
        var selected = false
        if let user = AuthServive.user {
            selected = favorite.followers.contains(where: { (u) -> Bool in
                u == user.id
            })
        }
        return selected
    }
    
    @objc
    func close() {
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
        dismiss(animated: true, completion: nil)
    }
}

extension FavoriteFollowViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        loadData()
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        if searchBar.text == "" && dataKeyword != "" {
            loadData()
        }
    }
}

extension FavoriteFollowViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! FavoriteLFollowTableViewCell
        let item = dataSource[indexPath.row]
        
        cell.followBtton.tag = indexPath.row
        cell.followBtton.addTarget(self, action: #selector(follow(sender:)), for: .touchUpInside)
        cell.renderView(data: item, selected: isFollow(favorite: item))
        
        return cell
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if searchBar.isFirstResponder {
            searchBar.resignFirstResponder()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let controller = FavoriteDetailViewController()
        controller.favorite = dataSource[indexPath.row]
        controller.didChange = handleDidChange
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 132
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if dataSource.count > 0 && indexPath.row == dataSource.count - 1 {
            if noMore {
                footerView.setStatus(.noMore)
            } else {
                footerView.setStatus(.loading)
                loadData(offset: dataSource.count)
            }
        }
    }
}

class FavoriteLFollowTableViewCell: FavoriteListTableViewCell {
    var followBtton: FollowButton!
    
    override func initView() {
        countOffsetY = -32
        super.initView()
        
        followBtton = FollowButton()
        contentView.addSubview(followBtton)
        followBtton.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(followerLabel.snp.bottom).offset(8)
            make.width.equalTo(followBtton.frame.width)
            make.height.equalTo(followBtton.frame.height)
        }
    }
    
    func renderView(data: FavoriteItem, selected: Bool) {
        super.renderView(data: data)
        followBtton.followed = selected
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        followBtton.setBackgroundColor()
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        followBtton.setBackgroundColor()
    }
}
