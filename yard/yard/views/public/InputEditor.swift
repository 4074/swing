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
    var shadowView: UIView?
    
    var heightDidChange: ((_ height: CGFloat, _ line: Int) -> Void)?
    var height: CGFloat = 20
    var lineSpacing: CGFloat = 2
    
    var didSend: ((_ text: String) -> Void)?
    var autoClose: Bool = true
    var maxTextCount: Int = 140
    var placeholderLabel: UILabel?
    var autoHidden: Bool = true
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.content
        shadowView = Shaper.addTopShadowView(view: self)
        
        textView = UITextView()
        self.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(8)
            make.trailing.equalToSuperview().inset(8)
            make.top.equalToSuperview().inset(8)
            make.bottom.equalToSuperview().inset(8)
        }
        textView.setFont(16)
        textView.setTextColor(Theme.textColor.b1)
        textView.isEditable = true
        textView.delegate = self
        textView.returnKeyType = .send
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainerInset = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        textView.isScrollEnabled = false
        textView.setCornerRadius(4)
        
        setPlaceholder()
        
        let style = NSMutableParagraphStyle()
        style.lineSpacing = lineSpacing
        style.alignment = .justified
        textView.typingAttributes = [
            NSAttributedString.Key.paragraphStyle: style,
            NSAttributedString.Key.font: textView.font!,
            NSAttributedString.Key.foregroundColor: Theme.textColor.b1
        ]
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if #available(iOS 12.0, *) {
            if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
                shadowView?.layer.shadowColor = Theme.color.shadow.cgColor
            }
        } else {
            // Fallback on earlier versions
        }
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
        if autoHidden {
            isHidden = true
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if (text == "\n") {
            if let d = didSend, !textView.text.isEmpty {
                d(textView.text)
            }
            if autoClose {
                textView.resignFirstResponder()
            }
            return false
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
        style.alignment = .justified
        let attributes = [
            NSAttributedString.Key.paragraphStyle: style,
            NSAttributedString.Key.font: textView.font!,
            NSAttributedString.Key.foregroundColor: Theme.textColor.b1
        ]
        
        var height = text.height(width: self.frame.width - 16 - textView.textContainerInset.left - textView.textContainerInset.right, attributes: attributes)
        let line = Int(ceil(height / CGFloat(22)))
        height = CGFloat(line) * 22
//        height += lineSpacing
        
        let inputHeight = height + textView.textContainerInset.top + textView.textContainerInset.bottom
        
        if inputHeight != self.height {
            self.height = inputHeight
            if let d = heightDidChange {
                d(inputHeight + 16, line)
            }
        }
    }
}
