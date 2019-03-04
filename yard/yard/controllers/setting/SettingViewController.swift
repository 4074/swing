//
//  SettingViewController.swift
//  yard
//
//  Created by wen on 2018/7/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class SettingViewController: UIViewController {
    
    var navigationBar: UINavigationBar!
    var backButton: UIBarButtonItem!
    var tableView: UITableView!
    
    var cellTypes = [
        ["info"],
        ["feedback", "about"],
        ["evaluate"],
        ["logout"]
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    func initView() {
        
        if let user = AuthServive.user {
            if !user.email.isEmpty {
                cellTypes[0].append("account")
            }
        } else {
            cellTypes.removeLast()
        }
        
        view.backgroundColor = UIColor.white
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "设置")
        backButton = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        
        tableView = UITableView(frame: CGRect.zero, style: .grouped)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 12))
        tableView.tableFooterView = UIView()
        tableView.sectionHeaderHeight = 12
        tableView.sectionFooterHeight = 0
        tableView.backgroundColor = Theme.color.background
        tableView.separatorStyle = .none
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    @objc func goBack() {
        _ = self.navigationController?.popViewController(animated: true)
    }
    
    @objc func handleImageDownloadSetting(sender: UISwitch) {
        MainService.setting.withoutImageOnWifi = sender.isOn
    }
    
    func logout() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        alert.view.tintColor = UIView().tintColor
        
        alert.addAction(UIAlertAction(title: "退出帐号", style: .destructive, handler: { (_) in
            AuthServive.logout()
            UIApplication.shared.keyWindow?.rootViewController = MainService.getRootViewController()
        }))
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

extension SettingViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return cellTypes.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes[section].count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = cellTypes[indexPath.section][indexPath.row]
        switch type {
//        case "wifi":
//            let cell = SettingTableViewSwitchCell()
//            cell.hasTopSeparator = false
//            cell.titleLabel.text = "省流量模式"
//            cell.tipsLabel.text = "仅在 WiFi 环境下才会自动加载图片"
//            cell.switchView.isOn = MainService.setting.withoutImageOnWifi
//            cell.switchView.addTarget(self, action: #selector(self.handleImageDownloadSetting(sender:)), for: .valueChanged)
//            return cell
//        case "clear":
//            let cell = SettingTableViewTipsCell()
//            cell.hasBottomSeparator = false
//            cell.titleLabel.text = "清除缓存"
//            cell.tipsLabel.text = "包括图片、文字缓存（共5.00MB）"
//            return cell
        case "info":
            let cell = SettingTableViewDefaultCell()
            cell.hasTopSeparator = false
            cell.titleLabel.text = "个人信息"
            return cell
        case "account":
            let cell = SettingTableViewDefaultCell()
            cell.hasTopSeparator = false
            cell.titleLabel.text = "修改密码"
            return cell
        case "notification":
            let cell = SettingTableViewDefaultCell()
            cell.hasBottomSeparator = false
            cell.titleLabel.text = "推送消息设置"
            return cell
        case "feedback":
            let cell = SettingTableViewDefaultCell()
            cell.hasTopSeparator = false
            cell.titleLabel.text = "意见反馈"
            return cell
        case "about":
            let cell = SettingTableViewDefaultCell()
            cell.hasBottomSeparator = false
            cell.titleLabel.text = "关于诗芸"
            return cell
        case "evaluate":
            let cell = SettingTableViewDefaultCell()
            cell.hasBottomSeparator = false
            cell.titleLabel.text = "评价诗芸"
            return cell
        case "logout":
            let cell = SettingTableViewButtonCell()
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            cell.hasBottomSeparator = false
            cell.titleLabel.text = "退出帐号"
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = cellTypes[indexPath.section][indexPath.row]
        tableView.deselectRow(at: indexPath, animated: true)
        switch type {
        case "info":
            if let user = AuthServive.user {
                let controller = MineEditViewController()
                controller.user = user.clone()
                navigationController?.pushViewController(controller, animated: true)
            } else {
                LoginViewController.present(parent: self)
            }
        case "account":
            if let _ = AuthServive.user {
                let controller = SettingPasswordViewController()
                controller.parentController = self
                navigationController?.pushViewController(controller, animated: true)
            } else {
                LoginViewController.present(parent: self)
            }
        case "feedback":
            if let _ = AuthServive.user {
                feedback()
            } else {
                LoginViewController.present(parent: self)
            }
        case "about":
            let controller = WebViewController()
            controller.url = Config.host + "page/about?version=" + Config.version
            navigationController?.pushViewController(controller, animated: true)
        case "evaluate":
            MainService.gotoAppStore()
        case "logout":
            logout()
        default:
            break
        }
    }
    
    func feedback() {
        if let _ = AuthServive.user {
            if let _ = AuthServive.admin {
                goFeedback()
            } else {
                AuthServive.loadAdmin().then{ _ -> Void in
                    self.goFeedback()
                }
            }
        }
    }
    
    func goFeedback() {
        if let sender = AuthServive.user, let admin = AuthServive.admin {
            var chat: Chat?
            for (_, c) in ChatService.chats {
                if c.partner.id == admin.id {
                    chat = c
                    break
                }
            }
            if chat == nil {
                chat = Chat(id: ChatService.idIndex, partner: admin, content: "", date: Utils.getTimestamp(), messages: [])
                ChatService.idIndex -= 1
            }
            
            let controller = ChatDetailViewController()
            controller.user = sender
            controller.chat = chat!
            navigationController?.pushViewController(controller, animated: true)
        }
    }
}

