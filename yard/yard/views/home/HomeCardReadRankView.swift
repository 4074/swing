//
//  HomeCardReadRankView.swift
//  yard
//
//  Created by wen on 2018/10/12.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class HomeCardReadRankView: HomeCardView {

    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var tableView: UITableView!
    var dataSource: HomeReadRank! {
        didSet {
            render()
        }
    }
    
    override var selectable: Bool {
        get {
            return false
        }
    }
    
    override func initView() {
        super.initView()
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.top.equalToSuperview().inset(24)
        }
        titleLabel.font = Theme.font.text.withSize(24)
        titleLabel.textColor = Theme.textColor.b1
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.textColor = Theme.textColor.b2
        
        tableView = UITableView()
        contentView.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(descriptionLabel.snp.bottom).offset(24)
            make.bottom.equalToSuperview().inset(24)
        }
        tableView.backgroundColor = Theme.color.content
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.register(ReadRankTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    func render() {
        titleLabel.text = dataSource.title
        descriptionLabel.text = dataSource.description
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    var hasSeparatorCell: Bool = false
}

extension HomeCardReadRankView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if let last = dataSource.data.last {
            if last.score == dataSource.data.count {
                return dataSource.data.count
            } else {
                hasSeparatorCell = true
                return dataSource.data.count + 1
            }
        }
        return dataSource.data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if hasSeparatorCell && indexPath.row == dataSource.data.count - 1 {
            let cell = ReadRankTableViewSeparatorCell()
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! ReadRankTableViewCell
        let item = dataSource.data[min(indexPath.row, dataSource.data.count - 1)]
        
        cell.render(data: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = dataSource.data[indexPath.row]
        MainService.pushUserViewController(navigation: controller?.navigationController, user: item.user)
    }
}

class ReadRankTableViewSeparatorCell: UITableViewCell {
    
    var titleLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(36)
        }
        titleLabel.font = UIFont.ionicon(of: 40)
        titleLabel.textColor = Theme.textColor.w3
        titleLabel.text = String.ionicon(with: .iosMore)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

class ReadRankTableViewCell: UITableViewCell {
    
    var scoreLabel: UILabel!
    var avatarView: AvatarView!
    var nameLabel: UILabel!
    var timeLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.content
        Shaper.setCellSelectedView(self)
        
        scoreLabel = UILabel()
        contentView.addSubview(scoreLabel)
        scoreLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.centerY.equalToSuperview()
        }
        scoreLabel.font = Theme.font.text.withSize(14)
        scoreLabel.textColor = Theme.textColor.b2
        
        avatarView = AvatarView(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.top.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(16)
            make.leading.equalToSuperview().inset(48)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalTo(avatarView.snp.trailing).offset(14)
        }
        nameLabel.font = Theme.font.text.withSize(15)
        nameLabel.textColor = Theme.textColor.b1
        
        timeLabel = UILabel()
        contentView.addSubview(timeLabel)
        timeLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(24)
        }
        timeLabel.font = Theme.font.text.withSize(10)
        timeLabel.textColor = Theme.textColor.b2
    }
    
    func render(data: HomeReadRankItem) {
        scoreLabel.text = String(data.score)
        scoreLabel.textColor = data.score > 3 ? Theme.textColor.b2 : Theme.color.yixinEditor.yellow.dark
        if data.score > 3 {
            scoreLabel.font = Theme.font.text.withSize(14)
        } else {
            scoreLabel.font = Theme.font.medium.withSize([18, 20, 18, 16][data.score])
        }
        
        avatarView.render(data: data.user)
        nameLabel.text = data.user.username
        
        let count = String(data.count)
        let attributedText = NSMutableAttributedString(string: "\(count) 首")
        attributedText.addAttributes([NSAttributedString.Key.font: Theme.font.text.withSize(14)], range: NSRange(location: 0, length: String(count).count))
        timeLabel.attributedText = attributedText
        
//        let hour = data.minute / 60
//        let minu = data.minute % 60
//
//        if hour > 0 {
//            let attributedText = NSMutableAttributedString(string: "\(hour)小时\(minu)分钟")
//            attributedText.addAttributes([NSAttributedString.Key.font: Theme.font.text.withSize(14)], range: NSRange(location: 0, length: String(hour).count))
//            attributedText.addAttributes([NSAttributedString.Key.font: Theme.font.text.withSize(14)], range: NSRange(location: String(hour).count + 2, length: String(minu).count))
//            timeLabel.attributedText = attributedText
//        } else {
//            let attributedText = NSMutableAttributedString(string: "\(minu)分钟")
//            attributedText.addAttributes([NSAttributedString.Key.font: Theme.font.text.withSize(14)], range: NSRange(location: 0, length: String(minu).count))
//            timeLabel.attributedText = attributedText
//        }
    }
}
