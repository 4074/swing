//
//  InputView.swift
//  yard
//
//  Created by wen on 2018/8/3.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class InputEditor: UIView {

    var textView: UITextView!
    var lineView: UIView!
    
    var heightDidChange: ((_ height: CGFloat, _ line: Int) -> Void)?
    var height: CGFloat = 20
    var lineSpacing: CGFloat = 2
    
    var didSend: ((_ text: String) -> Void)?
    var maxTextCount: Int = 140
    var placeholderLabel: UILabel?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = .white
        Shaper.addTopShadowView(view: self)
        
        textView = UITextView()
        self.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(12)
            make.trailing.equalToSuperview().inset(12)
            make.top.equalToSuperview().inset(4)
            make.bottom.equalToSuperview().inset(4)
        }
        textView.setFont(16)
        textView.setTextColor(Theme.textColor.black)
        textView.isEditable = true
        textView.delegate = self
        textView.returnKeyType = .send
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        
        setPlaceholder()
        
        let style = NSMutableParagraphStyle()
        style.lineSpacing = lineSpacing
        textView.typingAttributes = [
            NSAttributedStringKey.paragraphStyle.rawValue: style,
            NSAttributedStringKey.font.rawValue: textView.font!
        ]
    }
    
    func setPlaceholder(text: String = "这一刻的想法") {
        if let l = placeholderLabel {
            l.text = text
        } else {
            placeholderLabel = textView.addPlaceholder(text)
        }        
    }
}

extension InputEditor: UITextViewDelegate {
    func textViewDidEndEditing(_ textView: UITextView) {
        self.isHidden = true
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if (text == "\n") {
            if let d = didSend, !textView.text.isEmpty {
                d(textView.text)
            }
            textView.resignFirstResponder()
        }
        return true
    }
    
    func textViewDidChange(_ textView: UITextView) {
        var text = textView.text ?? ""
        if text.count > maxTextCount {
            text = String(text.prefix(maxTextCount))
            textView.text = text
        }
        
        let style = NSMutableParagraphStyle()
        style.lineSpacing = lineSpacing
        let attributes = [
            NSAttributedStringKey.paragraphStyle: style,
            NSAttributedStringKey.font: textView.font!
        ]
        
        var height = text.height(width: self.frame.width - 24, attributes: attributes)
        if text.isEmpty {
            height += lineSpacing
        }
        
        if height != self.height {
            self.height = height
            if let d = heightDidChange {
                let line = Int(ceil(height / CGFloat(22)))
                d(height + 24, line)
            }
        }
    }
}
