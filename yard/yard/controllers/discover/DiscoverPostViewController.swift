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
    var textView: UITextView!
    
    var pictureView: PictureView!
    var poetryView: DiscoverPostPoetryView!
    var actionView: DiscoverPostActionView!
    var likeListView: WikiLikeListView!
    var commentListView: WikiCommentListView!
    var shareButtonView: ShareButtonView?
    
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
        
        textView = UITextView()
        tableHeaderView.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(avatarImageView.snp.bottom).offset(16)
            make.height.equalTo(20)
        }
        textView.font = Theme.font.text.withSize(16)
        textView.textColor = Theme.textColor.black
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.isEditable = false
        
        pictureView = PictureView(width: view.frame.width - spacing * 2, data: [])
        tableHeaderView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalTo(textView.snp.bottom).offset(16)
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        pictureView.controller = self
        
        poetryView = DiscoverPostPoetryView()
        tableHeaderView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(pictureView.snp.bottom).offset(16)
            make.height.equalTo(90)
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
        textView.text = post.content
        
        pictureView.render(data: post.images, thumbnail: post.images.count == 1 ? post.images : post.thumbnails)
        pictureView.snp.updateConstraints { (make) in
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        poetryView.render(data: post.poetry)
        poetryView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryView.frame.height)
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
