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
        ["wifi", "feedback", "clear"],
        ["account", "notification"],
        ["device", "lisence", "upgrate", "logout"]
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    func initView() {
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
        tableView.tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 16))
        tableView.tableFooterView = UIView()
        tableView.sectionHeaderHeight = 16
        tableView.sectionFooterHeight = 0
        tableView.backgroundColor = Theme.color.grayBackground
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
        let alertController = Utils.alert("退出登录", message: "真的要退出登录吗？", controller: self, sure: {
            AuthServive.logout()
            UIApplication.shared.keyWindow?.rootViewController = MainService.getRootViewController()
        }, cancel: {
            
        })
        for action in alertController.actions {
            if action.title == "取消" {
                
            }
        }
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
        let row = indexPath.row
        switch indexPath.section {
        case 0:
            if row == 0 {
                let cell = SettingTableViewSwitchCell()
                cell.hasTopSeparator = false
                cell.titleLabel.text = "省流量模式"
                cell.tipsLabel.text = "仅在 WiFi 环境下才会自动加载图片"
                cell.switchView.isOn = MainService.setting.withoutImageOnWifi
                cell.switchView.addTarget(self, action: #selector(self.handleImageDownloadSetting(sender:)), for: .valueChanged)
                return cell
            } else if row == 1 {
                let cell = SettingTableViewSwitchCell()
                cell.titleLabel.text = "摇动发送反馈"
                cell.tipsLabel.text = "遇到问题？摇一摇手机就能反馈～"
                return cell
            } else {
                let cell = SettingTableViewTipsCell()
                cell.hasBottomSeparator = false
                cell.titleLabel.text = "清除缓存"
                cell.tipsLabel.text = "包括图片、文字缓存（共5.00MB）"
                return cell
            }
        case 1:
            let cell = SettingTableViewDefaultCell()
            if row == 0 {
                cell.hasTopSeparator = false
                cell.titleLabel.text = "帐号和密码"
            } else {
                cell.hasBottomSeparator = false
                cell.titleLabel.text = "推送消息设置"
            }
            return cell
        case 2:
            let cell = SettingTableViewDefaultCell()
            if row == 0 {
                cell.hasTopSeparator = false
                cell.titleLabel.text = "意见反馈"
            } else if row == 1 {
                let tipsCell = SettingTableViewTipsCell()
                tipsCell.titleLabel.text = "检查新版本"
                tipsCell.tipsLabel.text = "当前版本 2.12.0"
                return tipsCell
            } else if row == 2 {
                cell.titleLabel.text = "开源协议"
            } else {
                cell.hasBottomSeparator = false
                cell.titleLabel.text = "退出帐号"
            }
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let row = indexPath.row
        var height: CGFloat = 44
        switch indexPath.section {
        case 0:
            height = 60
        case 2:
            if row == 1 {
                height = 60
            }
        default:
            break
        }
        
        return height
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let row = indexPath.row
        tableView.deselectRow(at: indexPath, animated: true)
        switch indexPath.section {
        case 2:
            if row == 3 {
                logout()
            }
        default:
            break
        }
    }
}

