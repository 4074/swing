//
//  WikiPoetryContentView.swift
//  yard
//
//  Created by wen on 2018/3/21.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryContentView: UIView {

    var titleLabel: UILabel!
    var authorLabel: UILabel!
    var textView: UITextView!
    var dataSource: WikiPoetryContent!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    init(poetry: WikiPoetryContent) {
        super.init(frame: .zero)
        dataSource = poetry
        renderView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func computeFrame(_ poetry: WikiPoetryContent) -> CGRect {
        let width = DeviceInfo.resolution.width
        var height: CGFloat = 0
        
        height += titleLabel.frame.height
        height += 16
        
        height += poetry.author.height(withConstrainedWidth: width, font: authorLabel.font)
        height += 16
        
        height += textView.frame.height
        
        return CGRect(x: 0, y: 0, width: width, height: height)
    }
    
    func renderView() {
        let width = DeviceInfo.resolution.width - 32
        
        titleLabel = UILabel()
        titleLabel.setFont(Theme.font.text.withSize(18))
        titleLabel.setTextColor(Theme.textColor.black)
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.text = dataSource.title
        
        titleLabel.frame = CGRect(x: 0, y: 0, width: width, height: titleLabel.text!.height(withConstrainedWidth: width, font: titleLabel.font))
        self.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(titleLabel.frame.width)
            make.height.equalTo(titleLabel.frame.height)
        }
        
        authorLabel = UILabel()
        authorLabel.setFont(Theme.font.text.withSize(14))
        authorLabel.setTextColor(Theme.textColor.black)
        authorLabel.text = dataSource.author
        authorLabel.textAlignment = .center
        
        authorLabel.frame = CGRect(x: 0, y: 0, width: width, height: authorLabel.text!.height(withConstrainedWidth: width, font: authorLabel.font))
        self.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.width.equalTo(authorLabel.frame.width)
            make.height.equalTo(authorLabel.frame.height)
        }
        
        
        textView = UITextView()
        textView.setFont(Theme.font.text.withSize(14))
        textView.setTextColor(Theme.textColor.black)
        
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 8
        style.lineSpacing = 4
        style.alignment = .center
        
        textView.attributedText = NSAttributedString(string: dataSource.paragraghs.joined(separator: "\n"), attributes: [
            NSAttributedStringKey.paragraphStyle: style,
            NSAttributedStringKey.font: textView.font!,
            NSAttributedStringKey.foregroundColor: textView.textColor!
        ])
        
        var textViewHeight: CGFloat = 24
        let size = textView.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        textViewHeight = max(textViewHeight, size.height) + 32
        
        textView.frame = CGRect(x: 0, y: 0, width: width, height: textViewHeight)
        self.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(authorLabel.snp.bottom).offset(16)
            make.width.equalTo(DeviceInfo.resolution.width)
            make.height.equalTo(textViewHeight)
        }
        
        self.frame = computeFrame(dataSource)
    }
}
