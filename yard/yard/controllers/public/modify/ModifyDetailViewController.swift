//
//  ModifyDetailViewController.swift
//  yard
//
//  Created by wen on 2019/1/5.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class ModifyDetailViewController: BaseViewController {

    var modify: PoetryModify!
    var poetry: WikiPoetryContent!
    
    var scrollView: UIScrollView!
    var contentView: UIView!
    var avatarView: AvatarView!
    var nameButton: NameButton!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    func initView() {
        title = "勘误详情"
        initNavigationBar()
        
        scrollView = UIScrollView()
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerX.equalTo(scrollView)
            make.height.equalTo(view.frame.height - Consts.height.navigationBar)
        }
    }
    
    func renderView() {
        var height: CGFloat = 0
        let poetryView = PostPoetryView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 0))
        poetryView.render(data: poetry)
        poetryView.controller = self
        contentView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(32)
            make.height.equalTo(poetryView.frame.height)
        }
        
        height += 32 + poetryView.frame.height
        
        let applyView = ModifyDetailItemView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 0))
        contentView.addSubview(applyView)
        applyView.renderView(author: modify.author, content: modify.content, date: modify.date, status: "")
        if modify.reply != nil {
            applyView.frame = CGRect(x: 0, y: 0, width: applyView.frame.width, height: applyView.frame.height + 80)
        }
        applyView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(poetryView.snp.bottom).offset(32)
            make.height.equalTo(applyView.frame.height)
        }
        
        height += 32 + applyView.frame.height
        
        if let reply = modify.reply {
            let replyView = ModifyDetailItemView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 0))
            contentView.addSubview(replyView)
            replyView.renderView(author: reply.author, content: reply.content, date: reply.date, status: reply.status)
            replyView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(16)
                make.trailing.equalToSuperview().inset(16)
                make.top.equalTo(applyView.snp.bottom)
                make.height.equalTo(replyView.frame.height)
            }
            
            height += replyView.frame.height
        }
        
        height = max(height, contentView.frame.height)
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(height)
        }
    }
    
    func loadData() {
        view.showLoadingView(cover: scrollView)
        WikiService.loadPoetryContent(id: modify.pid).map{ poetry -> Void in
            self.poetry = poetry
            self.renderView()
            }.catch{error in
                
            }.finally {
                self.view.hideLoadingView()
        }
    }
}

class ModifyDetailItemView: UIView {
    
    var lineView: UIView!
    var iconLabel: UILabel!
    var avatarView: AvatarNameView!
    var dateLabel: UILabel!
    var contentLabel: UILabel!
    
    convenience init(author: UserLite, content: String, date: Int, status: String) {
        self.init(frame: .zero)
        renderView(author: author, content: content, date: date, status: status)
    }
    
    func renderView(author: UserLite, content: String, date: Int, status: String) {
        var height: CGFloat = 0
        
        iconLabel = UILabel(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
        addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.top.equalToSuperview().inset(16)
            make.leading.equalToSuperview()
            make.width.equalTo(iconLabel.frame.width)
            make.height.equalTo(iconLabel.frame.height)
        }
        
        iconLabel.layer.cornerRadius = iconLabel.frame.width / 2
        iconLabel.layer.masksToBounds = true
        iconLabel.textAlignment = .center
        
        switch status {
        case "已采纳":
            iconLabel.font = UIFont.ionicon(of: 32)
            iconLabel.text = String.ionicon(with: .iosCheckmark)
            iconLabel.textColor = Theme.textColor.success
            iconLabel.layer.backgroundColor = Theme.textColor.success.to(target: .white, ratio: 0.8).cgColor
        case "未采纳":
            iconLabel.font = UIFont.ionicon(of: 32)
            iconLabel.text = String.ionicon(with: .iosClose)
            iconLabel.textColor = Theme.textColor.error
            iconLabel.layer.backgroundColor = Theme.textColor.error.to(target: .white, ratio: 0.8).cgColor
        default:
            iconLabel.font = UIFont.ionicon(of: 24)
            iconLabel.text = String.ionicon(with: .iosBulbOutline)
            iconLabel.textColor = Theme.textColor.darkGray
            iconLabel.layer.backgroundColor = Theme.color.background.cgColor
            break
        }
        
        lineView = UIView()
        addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.centerX.equalTo(iconLabel)
            make.top.equalToSuperview()
            make.width.equalTo(0.5)
            make.bottom.equalToSuperview()
        }
        lineView.backgroundColor = Theme.color.darkBorder
        sendSubviewToBack(lineView)
        
        avatarView = AvatarNameView(avatar: author.avatar, name: author.username)
        addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalTo(iconLabel.snp.trailing).offset(16)
            make.top.equalTo(iconLabel)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        height += 16 + avatarView.frame.height
        
        dateLabel = UILabel()
        addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        dateLabel.text = Utils.getDateTextSinceNow(time: date)
        
        contentLabel = UILabel()
        addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView)
            make.trailing.equalToSuperview()
            make.top.equalTo(avatarView.snp.bottom).offset(12)
        }
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 0
        contentLabel.attributedText = NSAttributedString(string: content, attributes: PostTableViewCell.getContentTextAttributes())
        contentLabel.textAlignment = .justified
        
        print(contentLabel.frame.height)
        
        height += 12 + content.height(width: frame.width - 16, attributes: PostTableViewCell.getContentTextAttributes())
        
        frame = CGRect(x: 0, y: 0, width: frame.width, height: height)
    }
}
