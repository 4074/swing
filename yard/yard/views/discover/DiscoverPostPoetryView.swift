//
//  DiscoverPostPoetryView.swift
//  yard
//
//  Created by wen on 2018/8/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostPoetryView: UIView {
    
    var titleLabel: UILabel!
    var contentLabel: UILabel!
    var lineView: UIView!
    var minHeight: CGFloat = 60
    var maxTextHeight: CGFloat = 79
    var dataSource: WikiPoetryContent?
    var didSelected: ((WikiPoetryContent?) -> Void)?
    var controller: UIViewController?
    
    var active: Bool = false {
        didSet {
            backgroundColor = active ? Theme.color.grayBackground : Theme.color.grayBackgroundCellSelected
            
            
            if oldValue && !active {
                if let d = dataSource {
                    let next = WikiPoetryDetailViewController()
                    let poetry = WikiPoetrySummaryItem(
                        id: d.id,
                        title: d.title,
                        description: d.description,
                        author: d.author,
                        dynasty: d.dynasty
                    )
                    next.poetry = poetry
                    controller?.navigationController?.pushViewController(next, animated: true)
                }
                
                if let d = didSelected {
                    d(dataSource)
                }
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        print("touchesBegan")
        active = true
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        print("touchesEnded")
        if active {
            active = false
        }
    }
    
    func initView() {
        isUserInteractionEnabled = true
        backgroundColor = Theme.color.grayBackgroundCellSelected
        setCornerRadius(8)
        
        lineView = UIView()
        addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(3)
        }
        lineView.backgroundColor = Theme.color.tint
        
        titleLabel = UILabel()
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(12)
            make.height.equalTo(20)
        }
        titleLabel.font = Theme.font.text.withSize(16)
        titleLabel.textColor = Theme.textColor.black
        
        contentLabel = UILabel()
        addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.trailing.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 4
        contentLabel.lineBreakMode = .byTruncatingTail
    }
    
    func render(data: WikiPoetryContent?) {
        dataSource = data
        if let p = data {
            titleLabel.text = p.title
            
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = 2
            style.lineSpacing = 2
            style.alignment = .left
            
            let textAttributes: [NSAttributedStringKey : Any] = [
                NSAttributedStringKey.paragraphStyle: style,
                NSAttributedStringKey.font: contentLabel.font!,
                NSAttributedStringKey.foregroundColor: contentLabel.textColor!
            ]
            let text = p.paragraghs.joined(separator: "\n")
            var textHeight = text.height(width: contentLabel.frame.width, attributes: textAttributes)
            textHeight = min(textHeight, maxTextHeight)
            contentLabel.snp.makeConstraints { (make) in
                make.height.equalTo(textHeight)
            }
            contentLabel.attributedText = NSAttributedString(string: text, attributes: textAttributes)
            contentLabel.lineBreakMode = .byTruncatingTail
            
            setHeight(height: textHeight + 12 + 16 + 20)
        } else {
            setHeight(height: minHeight)
            titleLabel.text = ""
            contentLabel.text = ""
        }
    }
    
    func setHeight(height: CGFloat) {
        frame = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: height)
    }
    
    func setLineColor() {
        lineView.backgroundColor = Theme.color.tint
    }
}
