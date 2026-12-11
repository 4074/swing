//
//  DefaultNavigationBar.swift
//  huanono
//
//  Created by wen on 2017/12/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit

class DefaultNavigationItem: UINavigationItem {
    override var leftBarButtonItem: UIBarButtonItem? {
        get { super.leftBarButtonItem }
        set {
            DefaultNavigationBar.configureButtonItem(newValue, side: .left)
            super.leftBarButtonItem = newValue
        }
    }

    override var leftBarButtonItems: [UIBarButtonItem]? {
        get { super.leftBarButtonItems }
        set {
            newValue?.forEach { DefaultNavigationBar.configureButtonItem($0, side: .left) }
            super.leftBarButtonItems = newValue
        }
    }

    override var rightBarButtonItem: UIBarButtonItem? {
        get { super.rightBarButtonItem }
        set {
            DefaultNavigationBar.configureButtonItem(newValue, side: .right)
            super.rightBarButtonItem = newValue
        }
    }

    override var rightBarButtonItems: [UIBarButtonItem]? {
        get { super.rightBarButtonItems }
        set {
            newValue?.forEach { DefaultNavigationBar.configureButtonItem($0, side: .right) }
            super.rightBarButtonItems = newValue
        }
    }

    override func setLeftBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        DefaultNavigationBar.configureButtonItem(item, side: .left)
        super.setLeftBarButton(item, animated: animated)
    }

    override func setLeftBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        items?.forEach { DefaultNavigationBar.configureButtonItem($0, side: .left) }
        super.setLeftBarButtonItems(items, animated: animated)
    }

    override func setRightBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        DefaultNavigationBar.configureButtonItem(item, side: .right)
        super.setRightBarButton(item, animated: animated)
    }

    override func setRightBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        items?.forEach { DefaultNavigationBar.configureButtonItem($0, side: .right) }
        super.setRightBarButtonItems(items, animated: animated)
    }
}

class DefaultNavigationBar: UINavigationBar, UINavigationBarDelegate {
    enum ButtonSide {
        case left
        case right
    }

    static let buttonHorizontalOutset: CGFloat = -10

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

    override func pushItem(_ item: UINavigationItem, animated: Bool) {
        DefaultNavigationBar.removeButtonBackgrounds(from: item)
        super.pushItem(item, animated: animated)
    }

    override func setItems(_ items: [UINavigationItem]?, animated: Bool) {
        items?.forEach { DefaultNavigationBar.removeButtonBackgrounds(from: $0) }
        super.setItems(items, animated: animated)
    }

    static func removeButtonBackgrounds(from navItem: UINavigationItem) {
        navItem.leftBarButtonItems?.forEach { configureButtonItem($0, side: .left) }
        navItem.rightBarButtonItems?.forEach { configureButtonItem($0, side: .right) }
    }

    private static let usesCompatibilityDesign: Bool = {
        return (Bundle.main.object(forInfoDictionaryKey: "UIDesignRequiresCompatibility") as? Bool) ?? false
    }()

    static func configureButtonItem(_ item: UIBarButtonItem?, side: ButtonSide) {
        guard let item = item, !usesCompatibilityDesign else { return }
        removeButtonBackground(from: item)
        if #available(iOS 26.0, *) {
            let offset: CGFloat = side == .left ? -buttonHorizontalOutset : buttonHorizontalOutset
            item.imageInsets = UIEdgeInsets(top: 0, left: offset, bottom: 0, right: -offset)
            item.setTitlePositionAdjustment(UIOffset(horizontal: offset, vertical: 0), for: .default)
        }
    }

    static func removeButtonBackground(from item: UIBarButtonItem?) {
        guard let item = item, !usesCompatibilityDesign else { return }
        if #available(iOS 26.0, *) {
            item.hidesSharedBackground = true
            item.sharesBackground = false
        }
    }
}
