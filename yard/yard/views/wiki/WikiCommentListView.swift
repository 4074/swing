//
//  WikiCommentView.swift
//  yard
//
//  Created by wen on 2018/8/4.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCommentListView: UIView {

    var lineView: UIView!
    var tableView: TouchThroughTableView!
    var dataSource: [WikiPoetryComment] = [] {
        didSet {
            lineView.isHidden = dataSource.isEmpty
            tableView.reloadData()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        lineView = UIView()
        self.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(0.4)
        }
        lineView.backgroundColor = Theme.color.grayBorder
        lineView.isHidden = true
        
        tableView = TouchThroughTableView()
        self.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        tableView.tableFooterView = UIView()
        tableView.register(WikiCommentTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 64, bottom: 0, right: 16)
        tableView.separatorColor = Theme.color.grayBorder
        tableView.isScrollEnabled = false
        
        self.bringSubview(toFront: lineView)
    }

    func getHeight() -> CGFloat {
        var height: CGFloat = 0
        for item in dataSource {
            height += WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: item)
        }
        return height
    }
}

extension WikiCommentListView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCommentTableViewCell
        let comment = dataSource[indexPath.row]
        
        cell.hasBottomSeparator = indexPath.row == dataSource.count - 1 ? false : true
        cell.renderView(dataSource: comment)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let comment = dataSource[indexPath.row]
        let height = WikiCommentTableViewCell.getHeight(width: frame.width, dataSource: comment)
        
        return height
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}

class WikiCommentTableViewCell: TableViewSeparatorCell {
    
    var avatarView: UIImageView!
    var nameLabel: UILabel!
    var textView: UITextView!
    var dateLabel: UILabel!
    
    var avatarWidth: CGFloat = 36
    static var attributes: [NSAttributedStringKey: Any] {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 6
        return [
            NSAttributedStringKey.font: Theme.font.text.withSize(14),
            NSAttributedStringKey.paragraphStyle: style
        ]
    }
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        avatarView = UIImageView(frame: CGRect(x: 0, y: 0, width: avatarWidth, height: avatarWidth))
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(18)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.layer.cornerRadius = avatarWidth / 2
        avatarView.layer.masksToBounds = true
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView.snp.trailing).offset(12)
            make.top.equalTo(avatarView).offset(-2)
            make.height.equalTo(18)
        }
        nameLabel.font = Theme.font.text.withSize(16)
        nameLabel.textColor = Theme.textColor.green
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        dateLabel.textAlignment = .right
        
        textView = UITextView()
        contentView.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameLabel.snp.bottom).offset(10)
            make.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(18)
        }
        textView.font = Theme.font.text.withSize(14)
        textView.textColor = Theme.textColor.black
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.isEditable = false
    }
    
    func renderView(dataSource: WikiPoetryComment) {
        nameLabel.text = dataSource.name
        Shaper.setImage(imageView: avatarView, url: dataSource.avatar)
        dateLabel.text = Utils.getDateTextSinceNow(time: dataSource.time)
        
        textView.attributedText = NSAttributedString(string: dataSource.content, attributes: WikiCommentTableViewCell.attributes)
    }
    
    static func getHeight(width: CGFloat, dataSource: WikiPoetryComment) -> CGFloat {
        let textWidth = width - 48 - 32
        return 18 + 16 + 10 + dataSource.content.height(width: textWidth, attributes: attributes) + 18
    }
}
