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
    var contentFont: UIFont = Theme.font.text.withSize(16)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        textView.selectedTextRange = nil
    }
    
    init(poetry: WikiPoetryContent) {
        super.init(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: 0))
        dataSource = poetry
        renderView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func computeFrame(_ poetry: WikiPoetryContent) -> CGRect {
        let width = frame.width
        var height: CGFloat = 0
        
        height += 16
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
        titleLabel.setFont(Theme.font.text.withSize(20))
        titleLabel.setTextColor(Theme.textColor.b1)
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.text = dataSource.title
        
        titleLabel.frame = CGRect(x: 0, y: 0, width: width, height: titleLabel.text!.height(withConstrainedWidth: width, font: titleLabel.font))
        self.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(titleLabel.frame.width)
            make.height.equalTo(titleLabel.frame.height)
        }
        
        authorLabel = UILabel()
        authorLabel.setFont(Theme.font.text.withSize(14))
        authorLabel.setTextColor(Theme.textColor.b1)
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
        textView.isEditable = false
        textView.setFont(contentFont)
        textView.setTextColor(Theme.textColor.b1)
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.backgroundColor = nil
        
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 8
        style.lineSpacing = 4
        style.alignment = .left
        
        if dataSource.genre != .诗 {
            style.alignment = .justified
            style.firstLineHeadIndent = 28
        } else {
            style.alignment = .center
        }
        let textAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.paragraphStyle: style,
            NSAttributedString.Key.font: textView.font!,
            NSAttributedString.Key.foregroundColor: textView.textColor!
        ]
        let text = dataSource.paragraghs.joined(separator: "\n")
        textView.attributedText = NSAttributedString(string: text, attributes: textAttributes)
        
        let textViewWidth = dataSource.genre != .诗 ? (width - 32) : width
        var textViewHeight: CGFloat = 24
        let textHeight = text.height(width: textViewWidth, attributes: textAttributes)
        textViewHeight = max(textViewHeight, textHeight) + 32
        
//        if dataSource.genre != "诗" {
//            textViewHeight -= min(0, CGFloat(dataSource.paragraghs.count) - 2) * style.paragraphSpacing
//        }
        
        textView.frame = CGRect(x: 0, y: 0, width: textViewWidth, height: textViewHeight)
        self.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(dataSource.genre != .诗 ? 16 : 0)
            make.trailing.equalToSuperview().inset(dataSource.genre != .诗 ? 16 : 0)
            make.top.equalTo(authorLabel.snp.bottom).offset(16)
            make.height.equalTo(textViewHeight)
        }
        
        layoutIfNeeded()
        textViewHeight = textView.contentSize.height
        textView.frame = CGRect(x: 0, y: 0, width: textViewWidth, height: textViewHeight)
        textView.snp.updateConstraints { (make) in
            make.height.equalTo(textViewHeight)
        }
        
        self.frame = computeFrame(dataSource)
    }
}
