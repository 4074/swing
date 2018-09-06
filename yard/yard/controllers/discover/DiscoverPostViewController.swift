//
//  DiscoverPostViewController.swift
//  yard
//
//  Created by wen on 2018/8/30.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostViewController: BaseViewController {

    var post: PostItem!
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    var pictureView: PictureView!
    var poetryView: DiscoverPostPoetryView!
    var actionView: DiscoverPostActionView!
    var likeListView: WikiLikeListView!
    var commentListView: WikiCommentListView!
    var shareButtonView: ShareButtonView?
    
    var inputEditor: InputEditor!
    
    var tableView: UITableView!
    var tableHeaderView: UIView!
    
    let spacing: CGFloat = 16
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        renderPost()
    }
    
    func initView() {
        initNavigationBar()
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview().inset(Consts.height.tabBar)
        }
        tableView.tableFooterView = UIView()
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 338 + 144))
        tableView.tableHeaderView = tableHeaderView
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 36, height: 36))
        tableHeaderView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(12)
            make.centerY.equalTo(avatarImageView)
        }
        nameLabel.font = Theme.font.text.withSize(14)
        nameLabel.textColor = Theme.textColor.darkGray
        
        dateLabel = UILabel()
        tableHeaderView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(spacing)
            make.centerY.equalTo(nameLabel)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        
        contentLabel = UILabel()
        tableHeaderView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(avatarImageView.snp.bottom).offset(post.content.isEmpty ? 0 : 12)
            if post.content.isEmpty {
                make.height.equalTo(0)
            }
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.black
        
        pictureView = PictureView(width: view.frame.width - spacing * 2, data: [])
        tableHeaderView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            if !post.images.isEmpty {
                make.top.equalTo(contentLabel.snp.bottom).offset(12)
                make.width.equalTo(pictureView.frame.width)
                make.height.equalTo(pictureView.frame.height)
            } else {
                make.top.equalTo(contentLabel.snp.bottom)
                make.width.equalTo(0)
                make.height.equalTo(0)
            }
        }
        pictureView.controller = self
        
        poetryView = DiscoverPostPoetryView(frame: CGRect(x: 0, y: 0, width: view.frame.width - spacing * 2, height: 0))
        poetryView.render(data: post.poetry)
        tableHeaderView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            if post.poetry != nil {
                make.top.equalTo(pictureView.snp.bottom).offset(12)
                make.height.equalTo(poetryView.frame.height)
            } else {
                make.top.equalTo(pictureView.snp.bottom)
                make.height.equalTo(0)
            }
        }
        poetryView.controller = self
        
//        likeListView = WikiLikeListView(width: view.frame.width - 32, likes: dataSource.info.likes)
//        contentView.addSubview(likeListView)
//        likeListView.snp.makeConstraints { (make) in
//            make.leading.equalToSuperview().inset(16)
//            make.trailing.equalToSuperview().inset(16)
//            make.top.equalTo(descriptionView.snp.bottom).offset(16)
//            make.height.equalTo(likeListView.frame.height)
//        }
//
//        commentListView = WikiCommentListView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 80))
//        commentListView.dataSource = dataSource.info.comments
//        commentListView.frame = CGRect(x: 0, y: 0, width: view.frame.width - 32, height: commentListView.getHeight())
//        contentView.addSubview(commentListView)
//        commentListView.snp.makeConstraints { (make) in
//            make.leading.equalToSuperview()
//            make.trailing.equalToSuperview()
//            make.top.equalTo(likeListView.snp.bottom)
//            make.height.equalTo(commentListView.frame.height)
//        }
        
        
        let actionViewWrap = UIView()
        view.addSubview(actionViewWrap)
        actionViewWrap.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(Consts.height.tabBar)
        }
        Shaper.addTopShadowView(view: actionViewWrap)
        
        actionView = DiscoverPostActionView()
        actionViewWrap.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.trailing.equalToSuperview().inset(24)
            make.top.equalToSuperview()
            make.height.equalTo(44)
        }
    }

    func renderPost() {
        Shaper.setImage(imageView: avatarImageView, url: post.author.avatar)
        nameLabel.text = post.author.username
        dateLabel.text = Utils.getDateTextSinceNow(time: post.date)
        contentLabel.attributedText = NSAttributedString(string: post.content, attributes: DiscoverPostTableViewCell.getContentTextAttributes())
        
        if !post.images.isEmpty {
            pictureView.render(data: post.images, thumbnail: post.images.count == 1 ? post.images : post.thumbnails)
            pictureView.snp.updateConstraints { (make) in
                make.width.equalTo(pictureView.frame.width)
                make.height.equalTo(pictureView.frame.height)
            }
        }
    }
    
    func poetryDidSelected(data: WikiPoetryContent?) {
        if let d = data {
            let controller = WikiPoetryDetailViewController()
            let poetry = WikiPoetrySummaryItem(
                id: d.id,
                title: d.title,
                description: d.description,
                author: d.author,
                dynasty: d.dynasty
            )
            controller.poetry = poetry
            navigationController?.pushViewController(controller, animated: true)
        }
    }
}
