//
//  MineViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class MineViewController: UIViewController, UIGestureRecognizerDelegate {

    var navigationBar: UINavigationBar!
    var tableView: UITableView!
    
    var messageButton: UIBarButtonItem!
    var settingButton: UIBarButtonItem!
    
    var tableHeaderView: UIView!
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    
    var levelLabels: (title: UILabel, value: UILabel)!
    var wealthLabels: (title: UILabel, value: UILabel)!
    
    let cellTypes = [
        ["message", "动态", "favorite"],
        ["modify"]
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        listen()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        unlisten()
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleLoginSuccess), name: NotificationName.auth.loginSuccess, object: nil)
    }
    
    func unlisten() {
        NotificationCenter.default.removeObserver(self, name: NotificationName.auth.loginSuccess, object: nil)
    }
    
    @objc func handleLoginSuccess() {
        tableView.reloadData()
    }
    
    func initView() {
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        view.clipsToBounds = false
        
//        let messageImage = UIImage.ionicon(with: .email, textColor: UIColor.orange, size: CGSize(width: 27, height: 27))
//        messageButton = UIBarButtonItem(image: messageImage, style: .plain, target: self, action: #selector(self.handleSetting))
//        messageButton.tintColor = Theme.textColor.darkGray
//        navigationBar.topItem?.leftBarButtonItem = messageButton
        
        let settingImage = UIImage.ionicon(with: .iosSettings, textColor: UIColor.orange, size: CGSize(width: 27, height: 27))
        settingButton = UIBarButtonItem(image: settingImage, style: .plain, target: self, action: #selector(self.handleSetting))
        settingButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = settingButton
        
        tableView = UITableView(frame: CGRect.zero, style: .grouped)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.sectionHeaderHeight = 12
        tableView.sectionFooterHeight = 0
        tableView.clipsToBounds = false
        tableView.backgroundColor = Theme.color.grayBackground
        tableView.separatorStyle = .none
        
        tableView.dataSource = self
        tableView.delegate = self
        
        initTableHeaderView()
        
        renderTableHeaderView()
        
        view.bringSubview(toFront: navigationBar)
    }
    
    func initTableHeaderView() {
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 220))
        tableHeaderView.backgroundColor = Theme.color.white
        tableView.tableHeaderView = tableHeaderView
        
        avatarImageView = UIImageView()
        tableHeaderView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(80)
            make.height.equalTo(80)
        }
        avatarImageView.setCornerRadius(40)
        avatarImageView.backgroundColor = Theme.color.grayBackground
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(16)
        }
        nameLabel.setFont(Theme.font.text.withSize(16))
        nameLabel.setTextColor(Theme.textColor.black)
        nameLabel.text = "未登录"
        
        let lineView = UIView()
        tableHeaderView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(12)
        }
        lineView.backgroundColor = Theme.color.grayBackground
        
        let stackView = UIStackView()
        tableHeaderView.addSubview(stackView)
        stackView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalTo(lineView.snp.top).offset(-16)
            make.height.equalTo(36)
        }
        
        let stackLineView = UIView()
        stackView.addSubview(stackLineView)
        stackLineView.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
            make.width.equalTo(1)
            make.height.equalTo(16)
        }
        stackLineView.backgroundColor = Theme.textColor.extraLightGray
        
        let levelView = UIView()
        stackView.addArrangedSubview(levelView)
        levelLabels = addInfoLabels(superView: levelView)
        levelLabels.title.text = "经验等级"
        levelLabels.value.text = "30级"
        
        let wealthView = UIView()
        stackView.addArrangedSubview(wealthView)
        wealthLabels = addInfoLabels(superView: wealthView)
        wealthLabels.title.text = "诗气值"
        wealthLabels.value.text = "2,800"
        
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
    }
    
    func renderTableHeaderView() {
        if let user = AuthServive.user {
            nameLabel.text = user.username
            avatarImageView.image = UIImage(named: "avatar")
        }
    }
    
    func addInfoLabels(superView: UIView) -> (title: UILabel, value: UILabel) {
        let valueLabel = UILabel()
        superView.addSubview(valueLabel)
        valueLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
        }
        valueLabel.setFont(Theme.font.text.withSize(14))
        valueLabel.setTextColor(Theme.textColor.black)
        
        let titleLabel = UILabel()
        superView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        titleLabel.setFont(Theme.font.text.withSize(12))
        titleLabel.setTextColor(Theme.textColor.gray)
        
        return (titleLabel, valueLabel)
    }
    
    @objc
    func handleSetting() {
        
    }
}

extension MineViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return cellTypes.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes[section].count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = MineTableViewIconCell()
            if indexPath.row == 0 {
                cell.iconLabel.text = String.ionicon(with: .iosBell)
                cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.red.light.cgColor
                cell.iconLabel.textColor = Theme.color.yixinList.red.dark
                cell.titleLabel.text = "消息"
                cell.hasTopSeparator = false
            } else if indexPath.row == 1 {
                cell.iconLabel.text = String.ionicon(with: .iosEmail)
                cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.cyan.light.cgColor
                cell.iconLabel.textColor = Theme.color.yixinList.cyan.dark
                cell.titleLabel.text = "关注"
            } else {
                cell.iconLabel.text = String.ionicon(with: .iosStar)
                cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.yellow.light.cgColor
                cell.iconLabel.textColor = Theme.color.yixinList.yellow.dark
                cell.titleLabel.text = "收藏"
                cell.hasBottomSeparator = false
            }
            return cell
        case 1:
            let cell = MineTableViewIconCell()
            if indexPath.row == 0 {
                cell.iconLabel.text = String.ionicon(with: .iosBox)
                cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.blue.light.cgColor
                cell.iconLabel.textColor = Theme.color.yixinList.blue.dark
                cell.titleLabel.text = "我的勘误"
                cell.hasTopSeparator = false
                cell.hasBottomSeparator = false
            }
            return cell
        case 2:
            let cell = MineTableViewIconCell()
            if indexPath.row == 0 {
                cell.iconLabel.text = String.ionicon(with: .iosGear)
                cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.blue.light.cgColor
                cell.iconLabel.textColor = Theme.color.yixinList.blue.dark
                cell.titleLabel.text = "设置"
                cell.hasTopSeparator = false
                cell.hasBottomSeparator = false
            }
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
//        let count = tableView.numberOfRows(inSection: indexPath.section)
//        if indexPath.row == 0 {
//            if cell.subviews.count == 3 {
//                cell.subviews.first?.removeFromSuperview()
//            }
//
//        }
//        if indexPath.row == count - 1 {
//            if cell.subviews.count == 3 {
//                cell.subviews.last?.removeFromSuperview()
//            }
//        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 52
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if AuthServive.user == nil {
            self.present(LoginViewController(), animated: true, completion: nil)
            return
        }
        
        switch indexPath.section {
        case 3:
            if indexPath.row == 0 {
//                self.navigationController?.pushViewController(SettingViewController(), animated: true)
            }
        default:
            break
        }
    }
}
