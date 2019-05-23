//
//  JXPhotoBrowserRemovePlugin.swift
//  yard
//
//  Created by wen on 2018/9/6.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import JXPhotoBrowser
import LCActionSheet

/// 数字型页码指示器

//open class JXPhotoBrowserRemovePlugin: JXPhotoBrowserPlugin {
//    /// 字体
//    open var font = UIFont.ionicon(of: 28)
//    
//    /// 字颜色
//    open var textColor = UIColor.white
//    
//    /// 可指定中心点Y坐标
//    /// 若不指定，默认为20
//    open var centerY: CGFloat?
//    
//    open var didSelected: ((Int) -> Void)?
//    
//    /// 数字指示
//    open lazy var removeButton: UIButton = {
//        let button = UIButton()
//        button.titleLabel?.font = font
//        button.setTitle(String.ionicon(with: .iosTrash), for: .normal)
//        button.setTitleColor(textColor, for: .normal)
//        button.addTarget(self, action: #selector(handle), for: .touchUpInside)
//        return button
//    }()
//    
//    var actionSheet: LCActionSheet?
//    
//    /// 当前页码
//    open var currentPage = 0
//    
//    public init() {}
//    
//    open func photoBrowser(_ photoBrowser: JXPhotoBrowser, didChangedPageIndex index: Int) {
//        currentPage = index
//    }
//    
//    open func photoBrowser(_ photoBrowser: JXPhotoBrowser, viewDidAppear view: UIView, animated: Bool) {
//        // 页面出来后，再显示页码指示器
//        view.addSubview(removeButton)
//        layout()
//    }
//    
//    private func layout() {
//        guard let superView = removeButton.superview else { return }
//        removeButton.frame = CGRect(
//            x: superView.bounds.maxX - 60,
//            y: superView.bounds.minY + pageControlOffsetY + 2,
//            width: 60,
//            height: 36
//        )
//    }
//    
//    @objc
//    private func handle() {
//        if actionSheet == nil {
//            actionSheet = Shaper.createActionSheet(title: "要删除这张照片吗？", buttons: ["删除"], didSelected: {index in
//                if index == 1 {
//                    if let d = self.didSelected {
//                        d(self.currentPage)
//                    }
//                }
//            }, color: Theme.color.red)
//        }
//        
//        actionSheet!.show()
//    }
//    
//    private var pageControlOffsetY: CGFloat {
//        if let centerY = centerY {
//            return centerY
//        }
//        guard let superView = removeButton.superview else {
//            return 0
//        }
//        var offsetY: CGFloat = 0
//        if #available(iOS 11.0, *) {
//            offsetY = superView.safeAreaInsets.top
//        }
//        return offsetY
//    }
//}
