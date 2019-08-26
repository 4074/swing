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
    var itemWidth: CGFloat = 0
    var itemViews = [UIView]()
    var itemLabels = [UILabel?]()
    var lineView: UIView?
    var lineHeight: CGFloat = 0
    var activeLineView: UIView?
    var activeLineWidth: CGFloat = 20
    var activeLineHeight: CGFloat = 2
    var colors: (normal: UIColor, active: UIColor) = (Theme.textColor.b1, Theme.color.tint)
    var selectedIndex: Int = -1
    
    var isAnimating = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    init(items: [Any], itemWidth: CGFloat) {
        super.init(frame: .zero)
        initView()
        self.items = items
        self.itemWidth = itemWidth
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
                    make.edges.equalToSuperview()
                })
                itemLabel.textAlignment = .center
                itemLabel.font = Theme.font.medium.withSize(16)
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
            renderActive()
        }
    }
    
    func renderLine() {
        if lineView == nil {
            let line = UIView()
            self.addSubview(line)
            line.snp.makeConstraints{ (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(lineHeight)
            }
            line.backgroundColor = colors.normal
            lineView = line
        }
        
        if activeLineView == nil && !items.isEmpty {
            activeLineView = UIView()
            self.addSubview(activeLineView!)
            activeLineView!.snp.makeConstraints{ (make) in
                make.leading.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(activeLineHeight)
                make.width.equalTo(itemWidth)
            }
            
            let line = UIView()
            activeLineView!.addSubview(line)
            line.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.top.equalToSuperview()
                make.bottom.equalToSuperview()
                make.width.equalTo(activeLineWidth)
            }
            line.backgroundColor = colors.active
            line.layer.cornerRadius = activeLineHeight / 2
            line.layer.masksToBounds = true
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
            line.snp.updateConstraints{ (make) in
                make.leading.equalToSuperview().offset(itemWidth * CGFloat(selectedIndex))
            }
            
            isAnimating = true
            UIView.animate(withDuration: 0.2, animations: {
                self.layoutIfNeeded()
            }, completion: { bool in
                self.isAnimating = false
            })
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if #available(iOS 12.0, *) {
            if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
                colors = (
                    UIColor.fromHexString(colors.normal.toHexString()),
                    UIColor.fromHexString(colors.active.toHexString())
                )
                renderActive()
            }
        } else {
            // Fallback on earlier versions
        }
    }
    
    func setLinePosition(_ x: CGFloat) {
        if isAnimating {
            return
        }
        
        let itemWidth = getItemWidth(0)
        let left = x, right = x + itemWidth
        
        let c = colors.normal.toHexString()
        
        for (index, item) in itemLabels.enumerated() {
            guard let label = item else {
                continue
            }
            
            let itemLeft = CGFloat(index) * itemWidth
            let itemRight = itemLeft + itemWidth
            
            if itemLeft <= left && itemRight >= left {
                label.textColor = colors.active.to(target: colors.normal, ratio: (left - itemLeft) / itemWidth)
            } else if itemRight <= left {
                label.textColor = colors.normal
            } else if itemLeft <= right && itemRight >= right {
                label.textColor = colors.normal.to(target: colors.active, ratio: (right - itemLeft) / itemWidth)
            }
        }
        
        if let line = activeLineView {
            line.snp.updateConstraints{ (make) in
                make.leading.equalToSuperview().offset(x)
            }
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
        for view in itemViews {
            view.removeFromSuperview()
        }
        itemViews.removeAll()
        itemLabels.removeAll()
    }
    
    func getItemWidth(_ index: Int) -> CGFloat {
        return itemWidth
    }
}
