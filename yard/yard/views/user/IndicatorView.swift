//
//  IndicatorView.swift
//  yard
//
//  Created by wen on 2018/9/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class IndicatorView: UIView {

    var stackView: UIStackView!
    var labels: [(title: UILabel, value: UILabel)] = []
    var dataSource: [(title: String, value: String, didSelect: ((Int) -> Void)?)] = []
    var textColors: (title: UIColor, value: UIColor) = (Theme.textColor.gray, Theme.textColor.black)
    var fonts: (title: UIFont, value: UIFont) = (Theme.font.text.withSize(12), Theme.font.text.withSize(14))
    
    override init(frame: CGRect) {
        super.init(frame: CGRect(x: 0, y: 0, width: 200, height: 36))
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        stackView = UIStackView()
        self.addSubview(stackView)
        stackView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
    }
    
    func render(data: [(title: String, value: String, didSelect: ((Int) -> Void)?)]) {
        dataSource = data
        
        for (index, item) in data.enumerated() {
            let itemView = UIView()
            stackView.addArrangedSubview(itemView)
            let label = addLabel(superView: itemView)
            label.title.text = item.title
            label.value.text = item.value
            labels.append(label)
            
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleSelect(sender:)))
            itemView.tag = index
            itemView.addGestureRecognizer(tap)
            
            if index < data.count - 1 {
                let line = UIView()
                self.addSubview(line)
                line.snp.makeConstraints { (make) in
                    make.centerX.equalTo(itemView.snp.trailing)
                    make.centerY.equalToSuperview()
                    make.width.equalTo(1)
                    make.height.equalTo(16)
                }
                line.backgroundColor = Theme.textColor.extraLightGray
            }
        }
    }
    
    @objc
    func handleSelect(sender: UIGestureRecognizer) {
        if let index = sender.view?.tag, index < dataSource.count {
            dataSource[index].didSelect?(index)
        }
    }
    
    func addLabel(superView: UIView) -> (title: UILabel, value: UILabel) {
        let valueLabel = UILabel()
        superView.addSubview(valueLabel)
        valueLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
        }
        valueLabel.setFont(fonts.value)
        valueLabel.setTextColor(textColors.value)
        
        let titleLabel = UILabel()
        superView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        titleLabel.setFont(fonts.title)
        titleLabel.setTextColor(textColors.title)
        
        return (titleLabel, valueLabel)
    }
}
