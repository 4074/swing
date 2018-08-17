//
//  MineViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import Haneke

class MineViewController: BaseViewController, UIGestureRecognizerDelegate {

    var tableView: UITableView!
    
    var messageButton: UIBarButtonItem!
    var settingButton: UIBarButtonItem!
    
    var tableHeaderView: UIView!
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    
    var levelLabels: (title: UILabel, value: UILabel)!
    var wealthLabels: (title: UILabel, value: UILabel)!
    
    let cellTypes = [
        ["message", "opinion"],
        ["follow", "favorite", "modify", "history"]
    ]
    
    let cellTitles = [
        ["消息中心", "我的动态"],
        ["关注", "诗单", "我的编辑", "最近阅读"],
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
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
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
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
        initNavigationBar(title: "", withBack: false)
        view.clipsToBounds = false
        
//        let messageImage = UIImage.ionicon(with: .email, textColor: UIColor.orange, size: CGSize(width: 27, height: 27))
//        messageButton = UIBarButtonItem(image: messageImage, style: .plain, target: self, action: #selector(self.handleSetting))
//        messageButton.tintColor = Theme.textColor.darkGray
//        navigationBar.topItem?.leftBarButtonItem = messageButton
//        UIImage.ionicon(with: .iosSettings, textColor: UIColor.orange, size: CGSize(width: 27, height: 27))
        let settingImage = UIImage.init(icon: .ionicons(.iosSettings), size: CGSize(width: 34, height: 34))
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
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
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
            if let url = URL(string: user.avatar) {
                avatarImageView.hnk_setImageFromURL(url)
            }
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
        let controler = SettingViewController()
        navigationController?.pushViewController(controler, animated: true)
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
        let type = cellTypes[indexPath.section][indexPath.row]
        let title = cellTitles[indexPath.section][indexPath.row]
        let cell = MineTableViewIconCell()
        cell.titleLabel.text = title
        
        switch type {
        case "message":
            cell.iconLabel.text = String.ionicon(with: .iosNotifications)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.red.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.red.dark
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
        case "opinion":
            cell.iconLabel.text = String.ionicon(with: .iosPaper)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.green.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.green.dark
        case "follow":
            cell.iconLabel.text = String.ionicon(with: .iosMail)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.cyan.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.cyan.dark
        case "favorite":
            cell.iconLabel.text = String.ionicon(with: .iosFolderOpen)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.yellow.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.yellow.dark
        case "modify":
            cell.iconLabel.text = String.ionicon(with: .iosBrush)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.blue.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.blue.dark
        case "history":
            cell.iconLabel.text = String.ionicon(with: .iosCloudyNight)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.purple.light.cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.purple.dark
        default:
            break
        }
        
        return cell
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
        
        let type = cellTypes[indexPath.section][indexPath.row]
        
        switch type {
        case "favorite":
            let controller = FavoriteListViewController()
            navigationController?.pushViewController(controller, animated: true)
        case "history":
            let controller = ReadHistoryViewController()
            navigationController?.pushViewController(controller, animated: true)
        default:
            break
        }
    }
}
