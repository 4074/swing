//
//  FavoriteDetailViewController.swift
//  yard
//
//  Created by wen on 2018/8/9.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteDetailViewController: BaseViewController {

    var favorite: FavoriteItem!
    var editButton: UIBarButtonItem!
    var followButton: FollowButton!
    var unfollowButton: UIBarButtonItem!
    var tableView: WikiPoetryTableView!
    var tableHeaderView: UIView!
    var nameLabel: UILabel!
    var lockLabel: UILabel!
    var descriptionLabel: UILabel!
    var avatarNameView: AvatarNameView!
    var countLabel: UILabel!
    var followerLabel: UILabel!
    
    var dataSource: [WikiPoetrySummaryItem] = []
    
    var didChange: ((_ data: FavoriteItem, _ isRemove: Bool) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
        let image = UIImage.ionicon(with: .iosCreateOutline, textColor: .black, size: CGSize(width: 28, height: 28))
        
        if let user = AuthServive.user {
            if user.id == favorite.author.id {
                editButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(handleEdit))
                editButton.tintColor = Theme.textColor.darkGray
                navigationBar.topItem?.rightBarButtonItem = editButton
            } else {
                followButton = FollowButton()
                view.addSubview(followButton)
                followButton.snp.makeConstraints { (make) in
                    make.centerY.equalTo(navigationBar.snp.bottom).offset(-22)
                    make.trailing.equalToSuperview().inset(16)
                    make.width.equalTo(followButton.frame.width)
                    make.height.equalTo(followButton.frame.height)
                }
                followButton.followed = favorite.followers.contains(user.id)
                followButton.addTarget(self, action: #selector(follow), for: .touchUpInside)
            }
        }
        
        tableView = WikiPoetryTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.didScroll = scrollViewDidScroll
        tableView.didSelected = handleDidSelected
        tableView.controller = self
        tableView.previewDelegate = self
        tableView.didRemove = handlePoetryRemove
        
        if let user = AuthServive.user, user.id == favorite.author.id {
            tableView.editable = true
        } else {
            tableView.editable = false
        }
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 160))
        tableHeaderView.backgroundColor = Theme.color.white
        tableView.tableHeaderView = tableHeaderView
        tableHeaderView.snp.makeConstraints { (make) in
            make.leading.equalTo(tableView)
            make.width.equalTo(DeviceInfo.resolution.width)
            make.top.equalTo(tableView)
            make.height.equalTo(tableHeaderView.frame.height)
        }
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(8)
        }
        nameLabel.font = Theme.font.text.withSize(18)
        nameLabel.textColor = Theme.textColor.black
        nameLabel.textAlignment = .center
        
        lockLabel = UILabel()
        tableHeaderView.addSubview(lockLabel)
        lockLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(nameLabel)
            make.leading.equalTo(nameLabel.snp.trailing).offset(8)
        }
        lockLabel.font = UIFont.ionicon(of: 16)
        lockLabel.textColor = Theme.textColor.darkGray
        lockLabel.text = String.ionicon(with: .iosLock)
        
        descriptionLabel = UILabel()
        tableHeaderView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(nameLabel.snp.bottom).offset(8)
        }
        descriptionLabel.font = Theme.font.text.withSize(14)
        descriptionLabel.textColor = Theme.textColor.darkGray
        descriptionLabel.textAlignment = .center
        
        avatarNameView = AvatarNameView(avatar: favorite.author.avatar, name: favorite.author.username)
        tableHeaderView.addSubview(avatarNameView)
        avatarNameView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(descriptionLabel.snp.bottom).offset(24)
            make.width.equalTo(avatarNameView.frame.width)
            make.height.equalTo(avatarNameView.frame.height)
        }
        
        let line = UIView()
        tableHeaderView.addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(avatarNameView.snp.bottom).offset(16)
            make.height.equalTo(0.4)
        }
        line.backgroundColor = Theme.color.grayBorder
        
        countLabel = UILabel()
        tableHeaderView.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview().offset(DeviceInfo.resolution.width / -4)
            make.top.equalTo(line.snp.bottom).offset(10)
        }
        countLabel.font = Theme.font.text.withSize(12)
        countLabel.textColor = Theme.textColor.darkGray
        
        followerLabel = UILabel()
        tableHeaderView.addSubview(followerLabel)
        followerLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(countLabel)
            make.centerX.equalToSuperview().offset(DeviceInfo.resolution.width / 4)
        }
        followerLabel.font = Theme.font.text.withSize(12)
        followerLabel.textColor = Theme.textColor.darkGray
        followerLabel.textAlignment = .right
        
        let grayView = UIView()
        tableHeaderView.addSubview(grayView)
        grayView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(12)
        }
        grayView.backgroundColor = Theme.color.background
        
        renderFavorite()
    }
    
    func renderFavorite() {
        nameLabel.text = favorite.name
        descriptionLabel.text = favorite.description.isEmpty ? "暂无简介～" : favorite.description
        countLabel.text = "\(favorite.pids.count) 首诗词"
        lockLabel.isHidden = !favorite.privacy
        
        followerLabel.text = "\(favorite.followers.count) 个关注"
    }

    func loadData() {
        MineService.loadFavoritePoetry(id: favorite.id).map{ result -> Void in
            self.dataSource = result
            self.tableView.data = [WikiCollectionPoetryGroup(title: "", data: result)]
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        
        let title = y > 80 ? favorite.name : ""
        if navigationBar.topItem?.title != title {
            navigationBar.topItem?.title = title
        }
    }
    
    func handlePoetryRemove(_ data: WikiPoetrySummaryItem) {
        if let index = dataSource.firstIndex(where: { (item) -> Bool in
            return item.id == data.id
        }) {
            _ = MineService.setFavoritePoetry(pid: dataSource[index].id, addIds: [], removeIds: [favorite.id])
            dataSource.remove(at: index)
            tableView.data = [WikiCollectionPoetryGroup(title: "", data: dataSource)]
            
            if let i = favorite.pids.firstIndex(of: data.id) {
                favorite.pids.remove(at: i)
                if let d = didChange {
                    d(favorite, false)
                }
            }
        }
    }
    
    func handleDidSelected(_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) {
        let controller = WikiPoetryDetailViewController()
        controller.poetry = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func handleEdit() {
        let controller = FavoriteEditorViewController()
        controller.dataSource = favorite
        controller.didSave = handleEditSuccess
        present(controller, animated: true, completion: nil)
    }
    
    @objc
    func follow() {
        guard let user = AuthServive.user else {
            return
        }
        followButton.loading = true
        MineService.followFavorite(uid: user.id, id: favorite.id, follow: !followButton.followed).map{ result -> Void in
            self.favorite = result
            self.followButton.followed = !self.followButton.followed
            self.followButton.loading = false
            if let d = self.didChange {
                d(result, !self.followButton.followed)
            }
            }.catch{ error in
                
            }.finally {
                
        }
    }
    
    func handleEditSuccess(_ data: FavoriteItem, _ isRemove: Bool) {
        if let d = didChange {
            d(data, isRemove)
        }
        
        if isRemove {
            navigationController?.popViewController(animated: true)
        } else {
            favorite = data
            renderFavorite()
        }
    }
}

extension FavoriteDetailViewController: UIViewControllerPreviewingDelegate {
    
    func previewingContext(_ previewingContext: UIViewControllerPreviewing, commit viewControllerToCommit: UIViewController) {
        navigationController?.pushViewController(viewControllerToCommit, animated: true)
    }
    
    func previewingContext(_ previewingContext: UIViewControllerPreviewing, viewControllerForLocation location: CGPoint) -> UIViewController? {
        if let indexPath = self.tableView.indexPath(for: previewingContext.sourceView as! UITableViewCell) {
            let controller = WikiPoetryDetailViewController()
            controller.poetry = dataSource[indexPath.row]
            return controller
        }
        
        return nil
    }
}
