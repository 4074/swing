//
//  MineEditViewController.swift
//  yard
//
//  Created by wen on 2018/9/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class MineEditViewController: BaseViewController {

    var tableView: TouchThroughTableView!
    var tableHeaderView: UIView!
    
    var userView: UIView!
    var userBackgroundView: UIImageView!
    
    var avatarView: UIImageView!
    
    var user: User!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
    }
    
    func initView() {
        title = "编辑个人资料"
        initNavigationBar()
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 200))
        tableView.tableHeaderView = tableHeaderView
        tableView.tableFooterView = UIView()
        
        userView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 264))
        tableHeaderView.addSubview(userView)
        userView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(userView.frame.height)
        }
        
        userBackgroundView = UIImageView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderView.frame.height))
        userView.addSubview(userBackgroundView)
        userBackgroundView.image = UIImage(named: "g")
        userBackgroundView.contentMode = .scaleAspectFill
        userBackgroundView.layer.masksToBounds = true
        
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        userView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(44)
            make.width.equalTo(80)
            make.height.equalTo(80)
        }
        avatarView.setCornerRadius(40)
        avatarView.backgroundColor = Theme.color.grayBackground
        Shaper.setImage(imageView: avatarView, url: user.avatar)
    }

}
