//
//  HomeCardView.swift
//  yard
//
//  Created by wen on 2018/3/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeCardView: UIView {

    var contentView: UIView!
    var selectable: Bool {
        get {
            return true
        }
    }
    var controller: UIViewController?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.content
        renderTheme()
        
        self.layer.roundCornersWithShadow(radius: 16)
        
        contentView = UIView(frame: bounds)
        self.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        contentView.layer.cornerRadius = 16
        contentView.layer.masksToBounds = true
        
        if selectable {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleSelect))
            contentView.addGestureRecognizer(tap)
        }
    }
    
    func renderTheme() {
        self.layer.shadowColor = Theme.color.shadow.cgColor
        self.layer.shadowRadius = 12
        self.layer.shadowOpacity = 1
    }

    @objc func handleSelect() {
        
    }
}

class HomeCardLoadingView: HomeCardView {
    
    override var selectable: Bool {
        get {
            return true
        }
    }
   
    override func initView() {
        super.initView()
        contentView.addLoadingView().snp.remakeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
    }
}
