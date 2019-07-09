//
//  PoetryDetailAuthorView.swift
//  yard
//
//  Created by wen on 2018/10/14.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class PoetryDetailAuthorView: UIView {

    var titleLabel: UILabel!
    var textView: UITextView!
    var moreButton: UIButton!
    
    var attributes: [NSAttributedString.Key: Any] = [:]
    var controller: BaseViewController?
    var data: WikiAuthorGroupItem?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        clipsToBounds = true
        titleLabel = UILabel()
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(20)
        }
        titleLabel.font = Theme.font.text.withSize(16)
        titleLabel.textColor = Theme.textColor.tint
        titleLabel.text = "作者"
        
        moreButton = UIButton()
        addSubview(moreButton)
        moreButton.snp.makeConstraints { (make) in
            make.centerY.equalTo(titleLabel)
            make.trailing.equalToSuperview()
        }
        moreButton.setTitleColor(Theme.textColor.link, for: .normal)
        moreButton.titleLabel?.font = Theme.font.text.withSize(12)
        moreButton.setTitle("更多作品", for: .normal)
        moreButton.addTarget(self, action: #selector(handle), for: .touchUpInside)
        
        textView = UITextView()
        addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.bottom.equalToSuperview()
        }
        textView.setFont(Theme.font.text.withSize(14))
        textView.setTextColor(Theme.textColor.b1)
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isEditable = false
        textView.backgroundColor = nil
    }
    
    func render(data: WikiAuthorGroupItem) {
        if !data.name.isEmpty {
            self.data = data
            textView.attributedText = NSAttributedString(string: data.description, attributes: attributes)
            let textHeight = data.description.height(width: frame.width, attributes: attributes)
            
            frame = CGRect(x: 0, y: 0, width: frame.width, height: textHeight + 36)
        }
    }
    
    @objc
    func handle() {
        if let c = controller, let d = data {
            let next = WikiAuthorViewController()
            next.author = d
            c.navigationController?.pushViewController(next, animated: true)
        }
    }
}
