//
//  DefaultNavigationBar.swift
//  huanono
//
//  Created by wen on 2017/12/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit

class DefaultNavigationItem: UINavigationItem {}

class DefaultNavigationBar: UINavigationBar, UINavigationBarDelegate {
    var contentOffset: CGFloat?

    override init(frame: CGRect) {
        super.init(frame: frame)
        delegate = self
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        delegate = self
    }

    func position(for bar: UIBarPositioning) -> UIBarPosition {
        return .topAttached
    }
}
