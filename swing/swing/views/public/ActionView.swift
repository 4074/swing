//
//  BottomActionView.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class ActionView: UIView {

    var itemViews: [(view: UIView, image: UIImageView, label: UILabel)] = []
    var items: [(image: UIImage, title: String)] = []
    var isGlassStyle: Bool = false
    
    init(frame: CGRect, items: [(image: UIImage, title: String)], isGlassStyle: Bool = false) {
        self.isGlassStyle = isGlassStyle
        super.init(frame: frame)
        self.items = items
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = isGlassStyle ? .clear : Theme.color.content
        
        for (index, item) in items.enumerated() {
            let wrap = UIView(frame: CGRect(x: 0, y: 0, width: frame.width/CGFloat(items.count), height: frame.height))
            wrap.tag = index
            wrap.isUserInteractionEnabled = true
            self.addSubview(wrap)
            wrap.snp.makeConstraints { (make) in
                make.top.equalToSuperview()
                make.bottom.equalToSuperview()
                if index == 0 {
                    make.leading.equalToSuperview()
                } else {
                    make.leading.equalTo(itemViews[index - 1].view.snp.trailing)
                    make.width.equalTo(itemViews[index - 1].view)
                    if index == items.count - 1 {
                        make.trailing.equalToSuperview()
                    }
                }
            }
            
            let imageView = UIImageView()
            let titleLabel = UILabel()
            titleLabel.font = Theme.font.text.withSize(10)
            titleLabel.textColor = isGlassStyle ? Theme.textColor.b1 : Theme.textColor.b2
            titleLabel.text = item.title
            imageView.image = item.image

            if isGlassStyle {
                let stack = UIStackView(arrangedSubviews: [imageView, titleLabel])
                stack.axis = .vertical
                stack.alignment = .center
                stack.spacing = 3
                stack.isUserInteractionEnabled = false
                wrap.addSubview(stack)
                stack.snp.makeConstraints { (make) in
                    make.center.equalToSuperview()
                }
                imageView.snp.makeConstraints { (make) in
                    make.width.equalTo(item.image.size.width)
                    make.height.equalTo(item.image.size.height)
                }
            } else {
                wrap.addSubview(imageView)
                imageView.snp.makeConstraints { (make) in
                    make.centerX.equalToSuperview()
                    make.top.equalToSuperview().inset(8)
                    make.width.equalTo(item.image.size.width)
                    make.height.equalTo(item.image.size.height)
                }
                
                wrap.addSubview(titleLabel)
                titleLabel.snp.makeConstraints { (make) in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(imageView.snp.bottom).offset(4)
                }
            }
            
            itemViews.append((wrap, imageView, titleLabel))
        }
    }

}
