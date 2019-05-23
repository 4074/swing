//
//  FavoriteListTableView.swift
//  yard
//
//  Created by wen on 2018/8/9.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteListTableView: UIView {

    var data: [FavoriteItem] = [] {
        didSet {
            tableView.reloadData()
            if data.isEmpty {
                showEmptyView()
            } else {
                hideErrorView()
            }
        }
    }
    
    var tableView: UITableView!
    
    var didSelected: ((_ data: FavoriteItem) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        tableView = UITableView()
        addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
        tableView.register(FavoriteListTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
    }
}

extension FavoriteListTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! FavoriteListTableViewCell
        let item = data[indexPath.row]
        
        cell.renderView(data: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if let d = didSelected, indexPath.row < data.count {
            d(data[indexPath.row])
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 124
    }
}

class FavoriteListTableViewCell: TableViewSeparatorCell {
    
    var nameLabel: UILabel!
    var lockLabel: UILabel!
    var descriptionLabel: UILabel!
    var countLabel: UILabel!
    var countUnitLabel: UILabel!
    var followerLabel: UILabel!
    var avatarImageView: UIImageView!
    var authorLabel: UILabel!
    
    var countOffsetY: CGFloat = -12
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        selectedBackgroundView = UIView()
        selectedBackgroundView?.backgroundColor = Theme.color.background
        
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
            make.height.equalTo(124)
        }
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(24)
        }
        nameLabel.font = Theme.font.text.withSize(16)
        nameLabel.textColor = Theme.textColor.black
        
        lockLabel = UILabel()
        contentView.addSubview(lockLabel)
        lockLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(nameLabel)
            make.leading.equalTo(nameLabel.snp.trailing).offset(8)
        }
        lockLabel.font = UIFont.ionicon(of: 14)
        lockLabel.textColor = Theme.textColor.lightGray
        lockLabel.text = String.ionicon(with: .iosLock)
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.trailing.equalToSuperview().inset(80)
            make.top.equalTo(nameLabel.snp.bottom).offset(12)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.textColor = Theme.textColor.gray
//        descriptionLabel.numberOfLines = 2
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        contentView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(descriptionLabel.snp.bottom).offset(12)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        
        authorLabel = UILabel()
        contentView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarImageView)
            make.leading.equalTo(avatarImageView.snp.trailing).offset(4)
        }
        authorLabel.font = Theme.font.text.withSize(12)
        authorLabel.textColor = Theme.textColor.darkGray
        
        countUnitLabel = UILabel()
        contentView.addSubview(countUnitLabel)
        countUnitLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview().offset(countOffsetY)
            make.trailing.equalToSuperview().inset(16)
        }
        countUnitLabel.font = Theme.font.text.withSize(12)
        countUnitLabel.textColor = Theme.textColor.gray
        countUnitLabel.text = "首"
        
        countLabel = UILabel()
        contentView.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(countUnitLabel)
            make.trailing.equalTo(countUnitLabel.snp.leading).offset(-8)
        }
        countLabel.font = Theme.font.text.withSize(18)
        countLabel.textColor = Theme.textColor.black
        
        followerLabel = UILabel()
        contentView.addSubview(followerLabel)
        followerLabel.snp.makeConstraints { (make) in
            make.top.equalTo(countUnitLabel).offset(24)
            make.trailing.equalToSuperview().inset(16)
        }
        followerLabel.font = Theme.font.text.withSize(12)
        followerLabel.textColor = Theme.textColor.gray
    }
    
    func renderView(data: FavoriteItem) {
        nameLabel.text = data.name
        descriptionLabel.text = data.description.isEmpty ? "暂无简介～" : data.description
        countLabel.text = "\(data.pids.count)"
        lockLabel.isHidden = !data.privacy
        
        Shaper.setImage(imageView: avatarImageView, url: data.author.avatar)
        authorLabel.text = data.author.username
        if data.privacy {
            followerLabel.text = "私密诗单"
        } else {
            followerLabel.text = "\(data.followers.count)个关注"
        }
    }
}
