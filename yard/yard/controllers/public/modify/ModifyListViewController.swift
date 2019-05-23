//
//  ModifyListViewController.swift
//  yard
//
//  Created by wen on 2018/12/25.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class ModifyListViewController: BaseViewController {

    var addButton: UIBarButtonItem!
    var tableView: UITableView!
    var dataSource: [PoetryModify] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    var poetry: WikiPoetrySummaryItem?
    var params: [String: Any] = [:]
    var needRefresh: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if needRefresh {
            needRefresh = false
            loadData(silent: true)
        }
    }
    
    func initView() {
        title = title ?? "勘误记录"
        initNavigationBar()
        
        if poetry != nil {
            let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
            addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
            addButton.tintColor = Theme.textColor.tint
            navigationBar.topItem?.rightBarButtonItem = addButton
        }
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorColor = Theme.color.grayBorder
        tableView.register(WikiModifyTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }

    func loadData(silent: Bool = false) {
        if !silent {
            view.showLoadingView(cover: tableView)
        }
        WikiService.loadModify(params: params).map{ result -> Void in
            self.dataSource = result
            if result.isEmpty {
                self.view.showEmptyView(message: "发现了啥问题呢？")
            } else {
                self.view.hideErrorView()
            }
            }.catch({ (error) in
                self.dataSource = []
                self.view.showErrorView(error: error, retry: {
                    self.loadData(silent: silent)
                })
            }).finally {
                if !silent {
                    self.view.hideLoadingView()
                }
        }
    }
    
    @objc
    func create() {
        if let p = poetry {
            let controller = ModifyCreateViewController()
            controller.poetry = p
            needRefresh = true
            present(controller, animated: true, completion: nil)
        }
    }
}

extension ModifyListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiModifyTableViewCell
        
        let item = dataSource[indexPath.row]
        cell.render(data: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let controller = ModifyDetailViewController()
        controller.modify = dataSource[indexPath.row]
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
    
}

class WikiModifyTableViewCell: UITableViewCell {
    
    var iconLabel: UILabel!
    var contentLabel: UILabel!
    var dateLabel: UILabel!
    
    var avatarView: AvatarNameView!
    
    let statusColor: [String: UIColor] = [
        "已采纳": Theme.textColor.success,
        "待商榷": Theme.textColor.error,
        "待处理": Theme.textColor.darkGray
    ]
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
        iconLabel = UILabel(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.width.equalTo(iconLabel.frame.width)
            make.height.equalTo(iconLabel.frame.height)
        }

        iconLabel.layer.cornerRadius = iconLabel.frame.width / 2
        iconLabel.layer.masksToBounds = true
        iconLabel.textAlignment = .center
        
        avatarView = AvatarNameView(avatar: "", name: "", avatarSize: 16, fontSize: 12, spacing: 4)
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(contentView.snp.centerY).offset(-2)
            make.width.equalTo(80)
            make.height.equalTo(16)
        }
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalTo(avatarView)
            make.top.equalTo(avatarView.snp.bottom).offset(8)
        }
        dateLabel.font = UIFont.ionicon(of: 12)
        dateLabel.text = String.ionicon(with: .iosCalendarOutline)
        dateLabel.textAlignment = .right
        dateLabel.textColor = Theme.textColor.lightGray
        
        contentLabel = UILabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalTo(iconLabel.snp.trailing).offset(16)
            make.trailing.equalTo(avatarView.snp.leading).offset(-16)
            make.height.equalTo(38)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 2
    }
    
    func render(data: PoetryModify) {
        switch data.status {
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
        
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 4
        style.lineBreakMode = .byTruncatingTail
        style.alignment = .justified
        contentLabel.attributedText = NSAttributedString(string: data.content, attributes: [NSAttributedString.Key.paragraphStyle: style])
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date, withTime: false)
        avatarView.renderView(avatar: data.author.avatar, name: data.author.username)
        avatarView.snp.updateConstraints { (make) in
            make.width.equalTo(avatarView.frame.width)
        }
    }
}
