//
//  PostPoetryView.swift
//  yard
//
//  Created by wen on 2018/8/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class PostPoetryView: UIView {
    static let minHeight: CGFloat = 60
    static let maxTextHeight: CGFloat = 80
    
    var titleLabel: UILabel!
    var contentLabel: UILabel!
    var lineView: UIView!
    var dataSource: WikiPoetryContent?
    var didSelected: ((WikiPoetryContent?) -> Void)?
    var controller: UIViewController?
    
    var titleSpacing: CGFloat = 4
    var insets: UIEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
    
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
            make.leading.equalToSuperview().inset(insets.left)
            make.trailing.equalToSuperview().inset(insets.right)
            make.top.equalToSuperview().inset(insets.top)
            make.height.equalTo(20)
        }
        titleLabel.font = Theme.font.text.withSize(16)
        titleLabel.textColor = Theme.textColor.black
        
        contentLabel = UILabel()
        addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.trailing.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(titleSpacing)
            make.height.equalTo(0)
        }
        contentLabel.numberOfLines = 4
        contentLabel.lineBreakMode = .byTruncatingTail
    }
    
    static func getContentTextAttributes() -> [NSAttributedStringKey : Any] {
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 2
        style.lineSpacing = 2
        style.alignment = .left
        
        let textAttributes: [NSAttributedStringKey : Any] = [
            NSAttributedStringKey.paragraphStyle: style,
            NSAttributedStringKey.font: Theme.font.text.withSize(14),
            NSAttributedStringKey.foregroundColor: Theme.textColor.black
        ]
        
        return textAttributes
    }
    
    func render(data: WikiPoetryContent?, attributes: [NSAttributedStringKey : Any] = [:], maxHeight: CGFloat? = nil) {
        dataSource = data
        let attributes = attributes.isEmpty ? PostPoetryView.getContentTextAttributes() : attributes
        let height = PostPoetryView.computeHeight(width: frame.width, data: data, attributes: attributes, maxHeight: maxHeight)
        if let p = data {
            titleLabel.text = p.title
            contentLabel.snp.updateConstraints { (make) in
                make.height.equalTo(height.content)
            }
            let text = p.paragraghs.joined(separator: "\n")
            contentLabel.attributedText = NSAttributedString(string: text, attributes: attributes)
            contentLabel.lineBreakMode = .byTruncatingTail

        } else {
            titleLabel.text = ""
            contentLabel.text = ""
        }
        
        setHeight(height: height.view)
    }
    
    func setHeight(height: CGFloat) {
        frame = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: height)
    }
    
    func setLineColor() {
        lineView.backgroundColor = Theme.color.tint
    }
    
    static func computeHeight(width: CGFloat, data: WikiPoetryContent?, minHeight: CGFloat = minHeight, attributes: [NSAttributedStringKey : Any] = [:], maxHeight: CGFloat? = nil) -> (view: CGFloat, content: CGFloat) {
        var height = minHeight
        var textHeight: CGFloat = 0
        let attributes = attributes.isEmpty ? PostPoetryView.getContentTextAttributes() : attributes
        if let p = data {
            let maxHeight = maxHeight ?? maxTextHeight
            textHeight = maxHeight
            let text = p.paragraghs.joined(separator: "\n")
            textHeight = text.height(width: width - 32, attributes: attributes)
            textHeight = min(textHeight, maxHeight)
            
            height = textHeight + 16 + 20 + 12
        }
        return (height, textHeight)
    }
}
