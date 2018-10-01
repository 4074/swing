//
//  UTabColorControl.swift
//  yard
//
//  Created by wen on 2018/4/6.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class UTabColorControl: UIControl {
    
    var items = [Any]() {
        didSet {
            renderItems()
        }
    }
    var itemLabels = [UILabel]()
    var lineView: UIView?
    var colors: (normal: UIColor, active: UIColor) = (Theme.textColor.gray, Theme.color.tint)
    var font: UIFont = Theme.font.text.withSize(16)
    var selectedIndex: Int = -1
    var inset: CGFloat = 0
    var itemWidth: CGFloat = 0
    var spacing: CGFloat = 16
    var isAnimating = false
    var contentView: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    init(items: [Any]) {
        super.init(frame: .zero)
        initView()
        self.items = items
        renderItems()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = .clear
        contentView = UIView()
        self.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
    }
    
    func renderItems() {
        clearViews()
        
        for (index, item) in items.enumerated() {
            if let s = item as? String {
                let itemLabel = UILabel()
                self.addSubview(itemLabel)
                itemLabel.snp.makeConstraints({ (make) in
                    make.top.equalToSuperview()
                    make.bottom.equalToSuperview()
                    if let last = itemLabels.last {
                        make.leading.equalTo(last.snp.trailing).offset(spacing)
                    } else {
                        make.leading.equalToSuperview().inset(inset)
                    }
                    if itemWidth > 0 {
                        make.width.equalTo(itemWidth)
                    }
                })
                itemLabel.textAlignment = .center
                itemLabel.font = font
                itemLabel.text = s
                itemLabel.tag = index
                
                let tap = UITapGestureRecognizer(target: self, action: #selector(self.itemDidTap))
                itemLabel.isUserInteractionEnabled = true
                itemLabel.addGestureRecognizer(tap)
                
                itemLabels.append(itemLabel)
            } else {
                fatalError("UTabControl item must be a String")
            }
        }
        
//        renderLine()
        
        if !items.isEmpty {
            selectedIndex = 0
            renderActive()
        }
    }
    
    func renderLine(color: UIColor = Theme.color.lightGrayBorder) {
        if lineView == nil {
            let line = UIView()
            self.addSubview(line)
            line.snp.makeConstraints{ (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(0.4)
            }
            line.backgroundColor = color
            lineView = line
        }
    }
    
    func renderShadow() {
        contentView.backgroundColor = Theme.color.white
        Shaper.renderShadow(view: self)
    }

    func renderActive() {
        for (index, label) in itemLabels.enumerated() {
            label.textColor = index == selectedIndex ? colors.active : colors.normal
        }
    }
    
    @objc func itemDidTap(sender: UITapGestureRecognizer) {
        if let view = sender.view {
            if selectedIndex == view.tag {
                return
            }
            selectedIndex = view.tag
            renderActive()
            sendActions(for: .valueChanged)
        }
    }
    
    func clearViews() {
        for label in itemLabels {
            label.removeFromSuperview()
        }
        itemLabels.removeAll()
    }
}
