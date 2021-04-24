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
    
    var editButton: UIBarButtonItem!
    var settingButton: UIBarButtonItem!
    
    var tableHeaderView: UIView!
    var avatarView: AvatarView!
    var nameLabel: UILabel!
    var signatureLabel: UILabel!
    var arrowLabel: UILabel!
    var tagsView: TagsView!
    
    var dataSource: UserSummary? {
        didSet {
            renderTableHeaderView()
            tableView.reloadData()
        }
    }
    var loading: Bool = false
    
    let cellTypes = [
        ["message", "follow", "favorite"], ["modify", "history"]
    ]
    
    let cellTitles = [
        ["消息", "关注", "诗单"], ["我的勘误", "最近阅读"],
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        initView()
        listen()
//        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        renderHeader()
        loadData()
    }
    
//    override func viewDidDisappear(_ animated: Bool) {
//        super.viewDidDisappear(animated)
//        unlisten()
//    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleLoginSuccess), name: NotificationName.auth.loginSuccess, object: nil)
    }
    
    @objc func handleLoginSuccess() {
        tableView.reloadData()
        loadData()
    }
    
    func initView() {
        initNavigationBar(title: "", withBack: false)
        view.clipsToBounds = false
        
        let settingImage = UIImage.init(icon: .ionicons(.iosSettings), size: CGSize(width: 34, height: 34))
        settingButton = UIBarButtonItem(image: settingImage, style: .plain, target: self, action: #selector(self.handleSetting))
        settingButton.tintColor = Theme.textColor.b2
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
        tableView.backgroundColor = Theme.color.background
        tableView.separatorStyle = .none
        
        tableView.dataSource = self
        tableView.delegate = self
        
        initTableHeaderView()
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView).offset(188)
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView).offset(188)
        }
        
        view.bringSubviewToFront(navigationBar)
    }
    
    func initTableHeaderView() {
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 208))
        tableHeaderView.backgroundColor = Theme.color.content
        tableView.tableHeaderView = tableHeaderView
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        tableHeaderView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(80)
            make.height.equalTo(80)
        }
        avatarView.imageView.backgroundColor = Theme.color.background
        avatarView.enableToUserView = false
        avatarView.button.isEnabled = false
        
        arrowLabel = UILabel()
        tableHeaderView.addSubview(arrowLabel)
        arrowLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(avatarView)
            make.trailing.equalToSuperview().inset(24)
        }
        arrowLabel.font = UIFont.ionicon(of: 14)
        arrowLabel.textColor = Theme.textColor.w2
        arrowLabel.setIcon(icon: .ionicons(.iosArrowRight), iconSize: 14, color: Theme.textColor.b2)
        
        nameLabel = UILabel()
        tableHeaderView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(avatarView.snp.bottom).offset(16)
        }
        nameLabel.setFont(Theme.font.medium.withSize(16))
        nameLabel.setTextColor(Theme.textColor.b1)
        
        signatureLabel = UILabel()
        tableHeaderView.addSubview(signatureLabel)
        signatureLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(nameLabel.snp.bottom).offset(8)
        }
        signatureLabel.setFont(Theme.font.text.withSize(12))
        signatureLabel.setTextColor(Theme.textColor.b2)
        
        tagsView = TagsView()
        tableHeaderView.addSubview(tagsView)
        tagsView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(signatureLabel.snp.bottom).offset(8)
            make.width.equalTo(0)
            make.height.equalTo(0)
        }
        tagsView.textColor = Theme.textColor.b2
        tagsView.labelBackgroundColor = Theme.color.selected
        
        let lineView = UIView()
        tableHeaderView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(12)
        }
        lineView.backgroundColor = Theme.color.background
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleHeaderView))
        tableHeaderView.addGestureRecognizer(tap)
        
        renderHeader()
    }
    
    func renderHeader() {
        if let user = AuthServive.user {
            nameLabel.setTextColor(Theme.textColor.b1)
            nameLabel.text = user.username
            signatureLabel.text = user.signature
            tagsView.render(data: user.getTags())
            tagsView.snp.updateConstraints { (make) in
                make.width.equalTo(tagsView.frame.width)
                make.height.equalTo(tagsView.frame.height)
            }
            
            avatarView.render(data: user.toLite())
        }
    }
    
    func loadData() {
        if let user = AuthServive.user {
            if loading { return }
            loading = true
            if dataSource == nil {
                view.showLoadingView()
            }
            MineService.loadUserSummary(id: user.id).map{ result -> Void in
                self.dataSource = result
                }.catch{ error in
                    if self.dataSource == nil {
                        self.view.showErrorView(error: error, retry: {
                            self.loadData()
                        })
                    }
                }.finally {
                self.loading = false
                self.view.hideLoadingView()
            }
        } else {
            // TODO: Default User Summary
            nameLabel.text = "点击登录"
            nameLabel.textColor = Theme.textColor.b2
        }
    }
    
    @objc
    func handleHeaderView() {
        if let user = AuthServive.user {
            MainService.pushUserViewController(navigation: navigationController, user: user.toLite())
        } else {
            presentLoginView()
        }
    }
    
    func renderTableHeaderView() {
    }
    
    func presentLoginView() {
        let controller = LoginViewController()
        controller.didDisappear = { success -> Void in
            if success {
                self.renderHeader()
//                self.loadData()
            }
        }
        LoginViewController.present(parent: self, controller: controller)
    }
    
    @objc
    func handleSetting() {
//        if let _ = AuthServive.user {
            let controler = SettingViewController()
            navigationController?.pushViewController(controler, animated: true)
//        } else {
//            presentLoginView()
//        }
    }
    
    @objc
    func handleEdit() {
        if let user = AuthServive.user {
            let controller = MineEditViewController()
            controller.user = user.clone()
            navigationController?.pushViewController(controller, animated: true)
        }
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
        cell.badgeLabel.isHidden = true
        
        switch type {
        case "message":
            cell.iconLabel.text = String.ionicon(with: .iosFiling)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.red.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.red.dark
            cell.hasTopSeparator = false
            cell.hasBottomSeparator = false
            if let summary = dataSource {
                cell.badgeLabel.count = summary.notify
            }
        case "opinion":
            cell.iconLabel.text = String.ionicon(with: .iosPaper)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.green.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.green.dark
        case "follow":
            cell.iconLabel.text = String.ionicon(with: .mdEye)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.cyan.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.cyan.dark
            
            cell.centerLabel.isHidden = true
            cell.upLabel.isHidden = false
            cell.downLabel.isHidden = false
            
            if let summary = dataSource {
                let from = summary.follow.from
                let to = summary.follow.to
                let upText = NSMutableAttributedString(string: "\(to) 人关注我", attributes: [:])
                upText.addAttribute(NSAttributedString.Key.font, value: Theme.font.text.withSize(18), range: NSRange(location: 0, length: String(to).count))
                cell.upLabel.attributedText = upText
                cell.downLabel.text = "已关注\(from)人"
            }
            
        case "favorite":
            cell.iconLabel.text = String.ionicon(with: .iosFolderOpen)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.yellow.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.yellow.dark
            
            cell.centerLabel.isHidden = true
            cell.upLabel.isHidden = false
            cell.downLabel.isHidden = false
            
            if let summary = dataSource {
                let list = summary.favorite.list
                let poetry = summary.favorite.poetry
                let upText = NSMutableAttributedString(string: "创建 \(list) 个诗单", attributes: [:])
                upText.addAttribute(NSAttributedString.Key.font, value: Theme.font.text.withSize(18), range: NSRange(location: 3, length: String(list).count))
                cell.upLabel.attributedText = upText
                cell.downLabel.text = "收录\(poetry)首诗词"
            }
            
        case "modify":
            cell.iconLabel.text = String.ionicon(with: .iosBrush)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.blue.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.blue.dark
            
            cell.centerLabel.isHidden = true
            cell.upLabel.isHidden = false
            cell.downLabel.isHidden = false
            
            if let summary = dataSource {
                let success = summary.modify.success
                let total = summary.modify.total
                let upText = NSMutableAttributedString(string: "\(success) 次被采纳", attributes: [:])
                upText.addAttribute(NSAttributedString.Key.font, value: Theme.font.text.withSize(18), range: NSRange(location: 0, length: String(success).count))
                cell.upLabel.attributedText = upText
                cell.downLabel.text = "共提交\(total)次勘误"
            }
            
        case "history":
            cell.iconLabel.text = String.ionicon(with: .iosBook)
            cell.iconLabel.layer.backgroundColor = Theme.color.yixinList.purple.dark.withAlphaComponent(0.15).cgColor
            cell.iconLabel.textColor = Theme.color.yixinList.purple.dark
            
            cell.centerLabel.isHidden = false
            cell.upLabel.isHidden = true
            cell.downLabel.isHidden = true
            
            if let summary = dataSource {
                let history = summary.history
                let upText = NSMutableAttributedString(string: "本周 \(history) 首诗词", attributes: [:])
                upText.addAttribute(NSAttributedString.Key.font, value: Theme.font.text.withSize(18), range: NSRange(location: 3, length: String(history).count))
                cell.centerLabel.attributedText = upText
            }
            
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let user = AuthServive.user else {
            self.presentLoginView()
            return
        }
        
        let type = cellTypes[indexPath.section][indexPath.row]
        
        switch type {
        case "message":
            let controller = MineNotifyViewController()
            controller.user = user
            navigationController?.pushViewController(controller, animated: true)
        case "favorite":
            let controller = FavoriteListViewController()
            navigationController?.pushViewController(controller, animated: true)
        case "history":
            let controller = ReadHistoryViewController()
            navigationController?.pushViewController(controller, animated: true)
        case "follow":
            let controller = MineFollowViewController()
            controller.user = user
            navigationController?.pushViewController(controller, animated: true)
        case "modify":
            let controller = ModifyListViewController()
            controller.title = "我的勘误"
            controller.params = ["uid": user.id]
            navigationController?.pushViewController(controller, animated: true)
        default:
            break
        }
    }
}
