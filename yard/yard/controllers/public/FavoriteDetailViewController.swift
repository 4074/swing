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
    var tableView: WikiPoetryTableView!
    var tableHeaderView: UIView!
    var nameLabel: UILabel!
    var lockLabel: UILabel!
    var descriptionLabel: UILabel!
    var avatarImageView: UIImageView!
    var authorLabel: UILabel!
    var countLabel: UILabel!
    var followerLabel: UILabel!
    
    var dataSource: [WikiPoetrySummaryItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        loadData()
    }
    
    func initView() {
        initNavigationBar()
        
        let image = UIImage.ionicon(with: .iosCreateOutline, textColor: .black, size: CGSize(width: 28, height: 28))
        editButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(handleEdit))
        editButton.tintColor = Theme.textColor.darkGray
        
        navigationBar.topItem?.rightBarButtonItem = editButton
        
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
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 120))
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
        
        let line = UIView()
        tableHeaderView.addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(descriptionLabel.snp.bottom).offset(16)
            make.height.equalTo(0.4)
        }
        line.backgroundColor = Theme.color.grayBorder
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        tableHeaderView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(line.snp.bottom).offset(8)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        
        authorLabel = UILabel()
        tableHeaderView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarImageView)
            make.leading.equalTo(avatarImageView.snp.trailing).offset(4)
        }
        authorLabel.font = Theme.font.text.withSize(12)
        authorLabel.textColor = Theme.textColor.darkGray
        
        countLabel = UILabel()
        tableHeaderView.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarImageView)
            make.centerX.equalToSuperview()
            
        }
        countLabel.font = Theme.font.text.withSize(12)
        countLabel.textColor = Theme.textColor.darkGray
        
        followerLabel = UILabel()
        tableHeaderView.addSubview(followerLabel)
        followerLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarImageView)
            make.trailing.equalToSuperview().inset(16)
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
        grayView.backgroundColor = Theme.color.grayBackground
        
        nameLabel.text = favorite.name
        descriptionLabel.text = favorite.description.isEmpty ? "暂无简介～" : favorite.description
        countLabel.text = "\(favorite.pids.count)首诗词"
        lockLabel.isHidden = !favorite.privacy
        
        Shaper.setImage(imageView: avatarImageView, url: favorite.author.avatar)
        authorLabel.text = favorite.author.username
        followerLabel.text = "\(favorite.followers.count)个关注"
    }

    func loadData() {
        MineService.loadFavoritePoetry(id: favorite.id).then{ result -> Void in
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
    
    func handleDidSelected(_ data: WikiPoetrySummaryItem, _ cell: UITableViewCell) {
        let controller = WikiPoetryDetailViewController()
        controller.poetry = data
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func handleEdit() {
        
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
