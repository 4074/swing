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
    
    init(frame: CGRect, items: [(image: UIImage, title: String)]) {
        super.init(frame: frame)
        self.items = items
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        backgroundColor = Theme.color.content
        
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
            wrap.addSubview(imageView)
            imageView.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.top.equalToSuperview().inset(8)
                make.width.equalTo(item.image.size.width)
                make.height.equalTo(item.image.size.height)
            }
            imageView.image = item.image
            
            let titleLabel = UILabel()
            wrap.addSubview(titleLabel)
            titleLabel.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.top.equalTo(imageView.snp.bottom).offset(4)
            }
            titleLabel.font = Theme.font.text.withSize(10)
            titleLabel.textColor = Theme.textColor.b2
            titleLabel.text = item.title
            
            itemViews.append((wrap, imageView, titleLabel))
        }
    }

}
