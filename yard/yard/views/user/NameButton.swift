//
//  NameButton.swift
//  yard
//
//  Created by wen on 2018/9/10.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class NameButton: UIButton {
    
    var enableToUserView: Bool = true
    var dataSource: UserLite?
    var controller: UIViewController?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel?.font = Theme.font.text.withSize(14)
        setTitleColor(Theme.textColor.dark, for: .normal)
        setTitleColor(Theme.textColor.darkGray, for: .highlighted)
        addTarget(self, action: #selector(handle), for: .touchUpInside)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc
    func handle() {
        if let user = dataSource, let navigation = controller?.navigationController, enableToUserView {
            MainService.pushUserViewController(navigation: navigation, user: user)
        }
    }
    
    func render(data: UserLite) {
        dataSource = data
        setTitle(data.username, for: .normal)
    }
}

