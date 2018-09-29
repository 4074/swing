//
//  UserFollowListTableView.swift
//  yard
//
//  Created by wen on 2018/9/28.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class UserFollowListTableView: UITableView {

    var data: [UserForFollow] = [] {
        didSet {
            reloadData()
        }
    }
    var controller: BaseViewController?
    var didFollow: ((UserForFollow, Bool) -> Promise<Void>)?
    
    override init(frame: CGRect, style: UITableViewStyle) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.grayBackground
        tableFooterView = UIView()
        register(UserFollowListTableViewCell.self, forCellReuseIdentifier: "Cell")
        dataSource = self
        delegate = self
    }
    
    @objc
    func handleFollow(sender: FollowButton) {
        if sender.followed {
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            alert.view.tintColor = UIView().tintColor
            
            alert.addAction(UIAlertAction(title: "取消关注", style: .destructive, handler: { (_) in
                self.follow(index: sender.tag)
            }))
            
            alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
            controller?.present(alert, animated: true, completion: nil)
        } else {
            self.follow(index: sender.tag)
        }
    }
    
    func follow(index: Int) {
        let followResult = !self.data[index].followed
        self.data[index].followed = followResult
        self.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
        
        self.didFollow?(self.data[index], followResult).then{ _ -> Void in
            
        }.catch(execute: { (error) in
            self.data[index].followed = !followResult
            self.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
            self.controller?.displayToast(message: error.localizedDescription)
        })
    }
}

extension UserFollowListTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! UserFollowListTableViewCell
        let item = data[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row < data.count - 1
        cell.render(data: item)
        cell.followButton.tag = indexPath.row
        cell.followButton.addTarget(self, action: #selector(handleFollow(sender:)), for: .touchUpInside)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = data[indexPath.row]
        
        if let c = controller {
            let u = UserViewController()
            u.user = item.user
            c.navigationController?.pushViewController(u, animated: true)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
}

class UserFollowListTableViewCell: TableViewSeparatorCell {
    
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var signatureLabel: UILabel!
    var followButton: FollowButton!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.enableToUserView = false
        avatarView.button.isEnabled = false
        
        followButton = FollowButton()
        contentView.addSubview(followButton)
        followButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
            make.width.equalTo(followButton.frame.width)
            make.height.equalTo(followButton.frame.height)
        }
        
        nameButton = NameButton()
        contentView.addSubview(nameButton)
        nameButton.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(8)
            make.bottom.equalTo(contentView.snp.centerY).offset(8)
        }
        nameButton.isEnabled = false
        
        signatureLabel = UILabel()
        contentView.addSubview(signatureLabel)
        signatureLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameButton)
            make.top.equalTo(contentView.snp.centerY).offset(4)
            make.trailing.equalTo(followButton.snp.leading).offset(-16)
        }
        signatureLabel.font = Theme.font.text.withSize(12)
        signatureLabel.textColor = Theme.textColor.darkGray
    }
    
    func render(data: UserForFollow) {
        avatarView.render(data: data.user)
        nameButton.render(data: data.user)
        signatureLabel.text = data.signature
        followButton.followed = data.followed
    }
}
