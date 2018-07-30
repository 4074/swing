//
//  WikiPoetryDescriptionView.swift
//  yard
//
//  Created by wen on 2018/4/6.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryDescriptionView: UIView {

    var tabControl: UTabColorControl!
    var dataSource: WikiPoetryContent!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        tabControl = UTabColorControl(items: [])
    }

}
