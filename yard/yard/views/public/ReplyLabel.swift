//
//  ReplyLabel.swift
//  yard
//
//  Created by wen on 2018/9/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ActiveLabel

enum ReplyLabelSelectType {
    case author
    case reply
    case other
}

class ReplyLabel: UIView {
    
    var label: ActiveLabel!
    var dataSource: CommentReply!
    var didSelect: ((CommentReply, ReplyLabelSelectType) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = true
        label = ActiveLabel()
        label.isUserInteractionEnabled = true
        addSubview(label)
        label.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
        }
        label.font = Theme.font.text.withSize(14)
        label.textColor = Theme.textColor.darkGray
        label.numberOfLines = 0
        label.lineSpacing = 6
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesBegan(touches, with: event)
    }
    
    open override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesMoved(touches, with: event)
    }
    
    open override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        _ = onTouch(touch)
        super.touchesCancelled(touches, with: event)
    }
    
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if onTouch(touch) { return }
        super.touchesEnded(touches, with: event)
    }
    
    func onTouch(_ touch: UITouch) -> Bool {
        
        switch touch.phase {
        case .began, .moved:
            label.backgroundColor = Theme.color.grayBorder
        case .ended:
            label.backgroundColor = .clear
            handle(type: .other)
        case .cancelled:
            label.backgroundColor = .clear
        default:
            break
        }
        return true
    }
    
    func handle(type: ReplyLabelSelectType) {
        if let d = didSelect {
            d(dataSource, type)
        }
    }
    
    func render(data: CommentReply) {
        dataSource = data
        
        let text = "\(dataSource.author.username) 回复 \(dataSource.reply.username) \(dataSource.content)"
        
        let authorType = ActiveType.custom(pattern: "\(dataSource.author.username)")
        let replyType = ActiveType.custom(pattern: "\(dataSource.reply.username)")
        label.enabledTypes = [.mention, .hashtag, .url, authorType]
        label.customColor[authorType] = Theme.textColor.green
        label.customSelectedColor[authorType] = Theme.textColor.green.withAlphaComponent(0.8)
        label.customColor[replyType] = Theme.textColor.green
        label.customSelectedColor[replyType] = Theme.textColor.green.withAlphaComponent(0.8)
        
        label.text = text
        
        label.handleCustomTap(for: authorType) { _ in
            self.handle(type: .author)
        }
        label.handleCustomTap(for: replyType) { _ in
            self.handle(type: .reply)
        }
    }
    
}
