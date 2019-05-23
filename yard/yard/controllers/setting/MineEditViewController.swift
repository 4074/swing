//
//  MineEditViewController.swift
//  yard
//
//  Created by wen on 2018/9/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import SwiftDate
import PromiseKit

class MineEditViewController: BaseViewController {

    var doneButton: UIBarButtonItem!
    var tableView: TouchThroughTableView!
    var tableHeaderView: UIView!
    
    var userView: UIView!
    var userBackgroundView: UIImageView!
    var userBlackView: UIView!
    var backgroundButton: UIButton!
    
    var avatarView: UIImageView!
    var avatarWrapView: UIView!
    var avatarInnerView: UIView!
    var avatarButton: UIButton!
    
    var user: User!
    var fields: [[(key: String, title: String, tips: String, textField: UITextField?)]] = [
        [("account", "帐号", "绑定后可使用验证码快速登录", nil),
        ("username", "昵称", "2-14个字符，30天内限修改一次", nil),
        ("signature", "签名", "", nil)],
        [("sex", "性别", "", nil),
        ("birthday", "生日", "为你保密，只展示80后、85后、90后等", nil),
        ("location", "所在地", "", nil)]
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if user.mobile > 0 {
            fields[0][0].tips = ""
        }
        initView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let u = AuthServive.user {
            user = u
        }
        if user.mobile > 0 {
            fields[0][0].tips = ""
        }
        tableView.reloadData()
    }
    
    func initView() {
        title = "个人信息"
        initNavigationBar()
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 172))
        tableView.tableHeaderView = tableHeaderView
        tableView.tableFooterView = UIView()
        tableView.register(MineEditTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.backgroundColor = Theme.color.background
        tableView.dataSource = self
        tableView.delegate = self
//        tableView.allowsSelection = false
        
        userView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 172))
        tableHeaderView.addSubview(userView)
        userView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(userView.frame.height)
        }
        
        userBackgroundView = UIImageView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: tableHeaderView.frame.height))
        userView.addSubview(userBackgroundView)
        userBackgroundView.contentMode = .scaleAspectFill
        userBackgroundView.layer.masksToBounds = true
        Shaper.setImage(imageView: userBackgroundView, url: user.cover)
        
        userBlackView = UIView(frame: userBackgroundView.frame)
        userView.addSubview(userBlackView)
        userBlackView.backgroundColor = Theme.color.black.withAlphaComponent(0.3)
        
        avatarWrapView = UIView()
        userView.addSubview(avatarWrapView)
        avatarWrapView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(50)
            make.width.equalTo(72)
            make.height.equalTo(72)
        }
        avatarWrapView.setCornerRadius(36)
        avatarWrapView.backgroundColor = Theme.color.white
        
        avatarInnerView = UIView()
        avatarWrapView.addSubview(avatarInnerView)
        avatarInnerView.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
            make.width.equalTo(70)
            make.height.equalTo(70)
        }
        avatarInnerView.setCornerRadius(35)
        
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: 70, height: 70))
        avatarInnerView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.width)
        }
        avatarView.backgroundColor = Theme.color.background
        Shaper.setImage(imageView: avatarView, url: user.avatar)
        
        avatarButton = UIButton()
        avatarInnerView.addSubview(avatarButton)
        avatarButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(avatarInnerView.snp.centerY).offset(6)
            make.bottom.equalToSuperview()
        }
        avatarButton.backgroundColor = Theme.color.black.withAlphaComponent(0.4)
        avatarButton.titleLabel?.font = Theme.font.text.withSize(14)
        avatarButton.setTitle("更换", for: .normal)
        avatarButton.setTitleColor(Theme.textColor.white.withAlphaComponent(0.9), for: .normal)
        avatarButton.setTitleColor(Theme.textColor.white.withAlphaComponent(0.4), for: .highlighted)
        avatarButton.addTarget(self, action: #selector(editAvatar), for: .touchUpInside)
        
        backgroundButton = UIButton()
        userView.addSubview(backgroundButton)
        backgroundButton.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
            make.width.equalTo(100)
            make.height.equalTo(30)
        }
        backgroundButton.backgroundColor = Theme.color.black.withAlphaComponent(0.4)
        backgroundButton.titleLabel?.font = Theme.font.text.withSize(14)
        backgroundButton.setTitle(" 更换封面", for: .normal)
        backgroundButton.setImage(UIImage.ionicon(with: .iosCameraOutline, textColor: Theme.textColor.white.withAlphaComponent(0.9), size: CGSize(width: 24, height: 24)), for: .normal)
        backgroundButton.setTitleColor(Theme.textColor.white.withAlphaComponent(0.9), for: .normal)
        backgroundButton.setTitleColor(Theme.textColor.white.withAlphaComponent(0.4), for: .highlighted)
        backgroundButton.setCornerRadius(4)
        backgroundButton.addTarget(self, action: #selector(editCover), for: .touchUpInside)
    }
    
    @objc
    func editAvatar() {
//        let manager = HXPhotoManager(type: .photo)
//        let config = HXPhotoConfiguration()
//        config.photoMaxNum = 1
//        manager?.configuration = config
//        self.hx_presentAlbumListViewController(with: manager, delegate: nil)
        
        let controller = ImageSelectViewController()
        controller.image = avatarView.image
        controller.imageUrl = user.avatar
        controller.title = "个人头像"
        
        controller.didSave = { (image) -> Promise<String> in
            return MineService.upload(id: self.user.id, type: "avatar", image: RequestUploadFileItem.fromImage(image: image)).map{ result -> String in
                self.user.avatar = result
                Shaper.setImage(imageView: self.avatarView, url: self.user.avatar)
                AuthServive.user?.avatar = result
                _ = AuthServive.user?.save()
                return result
            }
        }
        
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func editCover() {
        let controller = ImageSelectViewController()
        controller.image = userBackgroundView.image
        controller.title = "封面图片"
        
        controller.didSave = { (image) -> Promise<String> in
            return MineService.upload(id: self.user.id, type: "cover", image: RequestUploadFileItem.fromImage(image: image)).map{ result -> String in
                self.user.cover = result
                Shaper.setImage(imageView: self.userBackgroundView, url: self.user.cover)
                AuthServive.user?.cover = result
                _ = AuthServive.user?.save()
                return result
            }
        }
        
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editMobile() {
        let controller = MineEditMobileViewController()
        controller.title = "绑定手机"
        controller.user = user
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editSex() {
        let controller = SelectViewController()
        controller.title = "修改性别"
        controller.dataSource = [(title: "", data: ["男", "女"])]
        controller.selected = user.sex
        controller.didSelect = {sex in
            self.user.sex = sex
            self.tableView.reloadData()
            _ = self.saveUser(key: "sex", value: sex)
        }
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editUsername() {
        let controller = MineEditUsernameViewController()
        controller.title = "修改昵称"
        controller.user = user
        controller.didUserChange = { result in
            self.user = result
            self.tableView.reloadData()
            AuthServive.user = result
            _ = AuthServive.user?.save()
        }
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editSignature() {
        let controller = TextEditViewController()
        controller.title = "修改签名"
        controller.text = user.signature
        controller.placeholder = "请填写签名"
        controller.didChange = { signature -> Promise<Any> in
            return Promise<Any>{ seal in
                if signature.isEmpty {
                    seal.reject(NSError(domain: "", code: 1001, userInfo: [
                        NSLocalizedDescriptionKey: "签名不能为空"
                    ]))
                }
                self.user.signature = signature
                self.tableView.reloadData()
                self.saveUser(key: "signature", value: signature).map{_ -> Void in
                    seal.fulfill("")
                }.catch{error in
                    seal.reject(error)
                }
            }
        }
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editBirthday() {
        let controller = DateEditViewController()
        controller.title = "修改生日"
        controller.didChange = { date -> Promise<Any> in
            let birthday = date.toString(.custom("yyyy-MM-dd"))
            return Promise<Any>{ seal in
                self.user.birthday = birthday
                self.tableView.reloadData()
                self.saveUser(key: "birthday", value: birthday).map{_ -> Void in
                    seal.fulfill("")
                    }.catch{error in
                        seal.reject(error)
                }
            }
        }
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func editLocation() {
        let controller = MineEditLocationViewController()
        controller.titles = ["选择国家", "选择省/自治区/直辖市", "选择市区县"]
        controller.didSelect = { r in
            var location = ""
            for item in r {
                if item.name == "中国" { continue }
                location += (!location.isEmpty ? " - " : "") + item.name
            }
            self.user.location = location
            self.tableView.reloadData()
            _ = self.saveUser(key: "location", value: location)
            self.navigationController?.popToViewController(self, animated: true)
        }
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func saveUser(key: String, value: String) -> Promise<Void> {
        return Promise<Void> { seal in
            MineService.saveUserInfo(id: user.id, key: key, value: value).map{ result -> Void in
                AuthServive.user = result
                _ = AuthServive.user?.save()
                seal.fulfill(())
                }.catch{ error in
                self.toast(error: error)
                seal.reject(error)
            }
        }
    }
}

extension MineEditViewController: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return fields.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return fields[section].count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! MineEditTableViewCell
        let item = fields[indexPath.section][indexPath.row]

        cell.titleLabel.text = item.title
        cell.tipsLabel.text = item.tips
        
        cell.hasBottomSeparator = indexPath.row != fields[indexPath.section].count - 1
        
        fields[indexPath.section][indexPath.row].textField = cell.textField
        cell.textField.isEnabled = false
        
        switch item.key {
        case "account":
            if user.mobile > 0 {
                cell.textField.text = String(user.mobile)
            } else {
                cell.textField.placeholder = "点击绑定手机"
            }
            
        case "username":
            cell.textField.text = user.username
        case "signature":
            cell.textField.placeholder = "请输入签名"
            cell.textField.text = user.signature
        case "sex":
            cell.textField.placeholder = "请选择"
            cell.textField.text = user.sex
        case "birthday":
            cell.textField.placeholder = "请选择"
            cell.textField.text = user.birthday
        case "location":
            cell.textField.placeholder = "请选择"
            cell.textField.text = user.location
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 12
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return fields[indexPath.section][indexPath.row].tips.isEmpty ? 44 : 64
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = fields[indexPath.section][indexPath.row]
        
        switch item.key {
        case "account":
            if user.mobile <= 0 {
                editMobile()
            }
        case "username":
            editUsername()
        case "signature":
            editSignature()
        case "sex":
            editSex()
        case "birthday":
            editBirthday()
        case "location":
            editLocation()
        default:
            break
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        for group in fields {
            for item in group {
                if let t = item.textField, t.isFirstResponder {
                    t.resignFirstResponder()
                }
            }
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        if y <= 0 {
            userBackgroundView.frame = CGRect(x: 0, y: y, width: view.frame.width, height: userView.frame.height - y)
            userBlackView.frame = userBackgroundView.frame
        }
    }
}

class MineEditTableViewCell: TableViewSeparatorCell {
    var titleLabel: UILabel!
    var textField: UITextField!
    var tipsLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(12)
            make.top.equalToSuperview().inset(12)
            make.width.equalTo(60)
            make.height.equalTo(20)
        }
        titleLabel.font = Theme.font.text.withSize(14)
        titleLabel.textColor = Theme.textColor.black
        
        textField = UITextField()
        contentView.addSubview(textField)
        textField.snp.makeConstraints { (make) in
            make.centerY.equalTo(titleLabel)
            make.leading.equalTo(titleLabel.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(16)
            make.height.equalTo(20)
        }
        textField.font = Theme.font.text.withSize(14)
        textField.textColor = Theme.textColor.black
        
        tipsLabel = UILabel()
        contentView.addSubview(tipsLabel)
        tipsLabel.snp.makeConstraints { (make) in
            make.top.equalTo(textField.snp.bottom).offset(8)
            make.leading.equalTo(textField)
        }
        tipsLabel.font = Theme.font.text.withSize(12)
        tipsLabel.textColor = Theme.textColor.gray
    }
}
