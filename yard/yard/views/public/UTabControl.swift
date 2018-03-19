//
//  UTabControl.swift
//  yard
//
//  Created by wen on 2018/3/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class UTabControl: UIControl {

    var items = [Any]() {
        didSet {
            renderItems()
        }
    }
    var itemViews = [UIView]()
    var itemLabels = [UILabel?]()
    var lineView: UIView?
    var activeLineView: UIView?
    var colors: (normal: UIColor, active: UIColor) = (Theme.textColor.gray, Theme.textColor.darkRed)
    var selectedIndex: Int = -1 {
        didSet {
            renderActive()
        }
    }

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
    }
    
    func renderItems() {
        clearViews()
        
        for item in items {
            if let s = item as? String {
                let itemView = UIView()
                setItemViewConstraint(itemView)
                
                let itemLabel = UILabel()
                itemView.addSubview(itemLabel)
                itemLabel.snp.makeConstraints({ (make) in
                    make.center.equalToSuperview()
                })
                itemLabel.textAlignment = .center
                itemLabel.font = Theme.font.text.withSize(14)
                itemLabel.text = s
                itemLabels.append(itemLabel)
            } else if let v = item as? UIView {
                setItemViewConstraint(v)
                itemLabels.append(nil)
            } else {
                fatalError("UTabControl item must be a String or UIView")
            }
        }
        
        renderLine()
        
        if !items.isEmpty {
            selectedIndex = 0
        }
    }
    
    func renderLine() {
        
        if lineView == nil {
            let line = UIView()
            self.addSubview(line)
            line.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(0.4)
            }
            line.backgroundColor = colors.normal
            lineView = line
        }
        
        if activeLineView == nil && !items.isEmpty {
            activeLineView = UIView()
            self.addSubview(activeLineView!)
            activeLineView!.backgroundColor = colors.active
        }
    }
    
    func setItemViewConstraint(_ view: UIView) {
        self.addSubview(view)
        view.snp.makeConstraints({ (make) in
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            if let last = itemViews.last {
                make.leading.equalTo(last.snp.trailing)
                make.width.equalTo(last)
            } else {
                make.leading.equalToSuperview()
            }
            if itemViews.count == items.count - 1 {
                make.trailing.equalToSuperview()
            }
        })
        view.tag = itemViews.count
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.itemDidTap(sender:)))
        view.addGestureRecognizer(tap)
        
        itemViews.append(view)
    }
    
    func renderActive() {
        for (index, item) in itemLabels.enumerated() {
            if let label = item {
                label.textColor = index == selectedIndex ? colors.active : colors.normal
            }
        }
        
        if let line = activeLineView {
            line.snp.remakeConstraints{ (make) in
                make.leading.equalTo(itemViews[selectedIndex])
                make.bottom.equalToSuperview()
                make.height.equalTo(1.2)
                make.trailing.equalTo(itemViews[selectedIndex])
            }
            UIView.animate(withDuration: 0.2, animations: {
                self.layoutIfNeeded()
            })
        }
    }
    
    @objc func itemDidTap(sender: UITapGestureRecognizer) {
        if let view = sender.view {
            if selectedIndex == view.tag {
                return
            }
            selectedIndex = view.tag
            sendActions(for: .valueChanged)
        }
    }
    
    func clearViews() {
        for view in itemViews {
            view.removeFromSuperview()
        }
        itemViews.removeAll()
        itemLabels.removeAll()
    }
}
