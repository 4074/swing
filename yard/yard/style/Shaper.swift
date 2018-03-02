//
//  Shaper.swift
//  huanono
//
//  Created by wen on 2016/12/20.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import UIKit
import SnapKit
import IoniconsKit
import ExtensionKit

class Shaper {
    static func setDefaultNavigationBar(bar: DefaultNavigationBar, title: String = "") {
        bar.pushItem(UINavigationItem(title: title), animated: false)
        bar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.textColor.navigation]
        bar.barTintColor = UIColor.white
        bar.tintColor = Theme.color.green
        bar.layer.shadowColor = Theme.color.grayBorder.cgColor
    }
    
    static func addDefaultNavigationBar(view: UIView, title: String = "") -> DefaultNavigationBar {
        let navigationBar = DefaultNavigationBar(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: Consts.height.navigationBar))

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(navigationBar.frame.height)
        }
        
        self.setDefaultNavigationBar(bar: navigationBar, title: title)
        return navigationBar
    }
    
    static func addBackButton(_ navigationBar: UINavigationBar, action: Selector? = nil) -> UIBarButtonItem {
        let image = UIImage.ionicon(with: .iosArrowLeft, textColor: UIColor.orange, size: CGSize(width: 27, height: 27))
        let backButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        
        navigationBar.topItem?.leftBarButtonItem = backButton
        backButton.action = action
        
        return backButton
    }
    
    static func createDefaultCollectionView(_ width: CGFloat, count: Int, cellSpacing: CGFloat, insets: UIEdgeInsets = UIEdgeInsets.zero, cellHeight: CGFloat? = nil) -> TouchThroughCollectionView {
        let layout = UICollectionViewFlowLayout()
        let cellWidth = (width - insets.left - insets.right - cellSpacing * CGFloat(count - 1)) / CGFloat(count)
        
        layout.itemSize = CGSize(width: cellWidth, height: cellHeight ?? cellWidth)
        layout.minimumInteritemSpacing = cellSpacing
        layout.sectionInset = insets
        
        let collectionView = TouchThroughCollectionView(frame: CGRect.zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .white
        
        return collectionView
    }
}
