//
//  TabViewController.swift
//  huanono
//
//  Created by wen on 2017/12/15.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit
import IoniconsKit

class TabViewController: UITabBarController {
    
    var currentIndex: Int = 0
    
    let titles = ["今日", "发现", "文库", "我"]
    let icons: [[String: Ionicons]] = [
        ["default": .iosBrowsersOutline, "selected": .iosBrowsersOutline],
        ["default": .iosCompassOutline, "selected": .iosCompassOutline],
        ["default": .iosBookOutline, "selected": .iosBookOutline],
        ["default": .iosPersonOutline, "selected": .iosPersonOutline]
    ]
    let imageSize = CGSize(width: 24, height: 24)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        delegate = self
        
        AuthServive.loadAdmin()
        SocketService.onBadge { [weak self] (badge) in
            DispatchQueue.main.async {
                self?.updateMineBadge(visible: badge.mine.has)
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if #unavailable(iOS 26.0) {
            tabBar.layer.shadowPath = UIBezierPath(rect: tabBar.bounds).cgPath
        }
    }
    
    func configureTabBarShadow() {
        if #available(iOS 26.0, *) {
            tabBar.layer.shadowOpacity = 0
            tabBar.layer.shadowPath = nil
            return
        }
        tabBar.clipsToBounds = false
        tabBar.layer.masksToBounds = false
        tabBar.layer.shadowColor = Theme.color.shadow.resolvedColor(with: traitCollection).cgColor
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -2)
        tabBar.layer.shadowRadius = 8
        tabBar.layer.shadowOpacity = 1
        tabBar.layer.shadowPath = UIBezierPath(rect: tabBar.bounds).cgPath
    }
    
    func configureTabBarAppearance() {
        if #available(iOS 26.0, *) {
            tabBar.isTranslucent = true
            tabBar.backgroundColor = nil
            tabBar.tintColor = Theme.color.barTint
            tabBar.unselectedItemTintColor = nil
            tabBarMinimizeBehavior = .onScrollDown
            return
        }

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Theme.color.content
        appearance.shadowColor = .clear
        appearance.shadowImage = UIImage()
        
        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = Theme.textColor.b2
        itemAppearance.selected.iconColor = Theme.color.barTint
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: Theme.textColor.b2
        ]
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: Theme.color.barTint
        ]
        
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance
        
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
    
    func initView() {
        let controllers: [UIViewController] = [
            HomeViewController(),
            DiscoverViewController(),
            WikiViewController(),
            MineViewController()
        ]
        
        for (index, controller) in controllers.enumerated() {
            let title = titles[index]
            let image = UIImage.ionicon(with: icons[index]["default"]!, textColor: Theme.textColor.b2, size: imageSize).withRenderingMode(.alwaysTemplate)
            let imageSelected = UIImage.ionicon(with: icons[index]["selected"]!, textColor: Theme.color.barTint, size: imageSize).withRenderingMode(.alwaysTemplate)
            let item = UITabBarItem(title: title, image: image, selectedImage: imageSelected)
            item.tag = index
            controller.tabBarItem = item
        }
        
        self.viewControllers = controllers
        
        if #available(iOS 26.0, *) {
            configureTabBarAppearance()
            configureTabBarShadow()
        } else {
            tabBar.tintColor = Theme.color.barTint
            tabBar.unselectedItemTintColor = Theme.textColor.b2
            tabBar.isTranslucent = false
            tabBar.backgroundColor = Theme.color.content
            configureTabBarAppearance()
            configureTabBarShadow()
        }
    }

    func updateMineBadge(visible: Bool) {
        guard let items = tabBar.items, items.count > 3 else { return }
        items[3].badgeColor = Theme.color.tint
        items[3].badgeValue = visible ? "" : nil
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if let prev = previousTraitCollection?.userInterfaceStyle, prev != traitCollection.userInterfaceStyle {
            renderTheme()
        }
    }
    
    func renderTheme() {
        configureTabBarAppearance()
        configureTabBarShadow()
    }
}

extension TabViewController: UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if selectedIndex == 0, let c = viewController as? HomeViewController {
            if currentIndex == 0 || c.needRefresh {
                c.scrollToLeft(force: currentIndex == 0)
            }
        }
        currentIndex = selectedIndex
    }
    
}

public extension UITabBarController {
    func addDotAtTabBarItemIndex(index: Int, radius: CGFloat = 4, color : UIColor = UIColor.red, text : String? = nil, xOffset: CGFloat = 0, yOffset: CGFloat = 0) {
        let itemIndex = index >= (tabBar.items?.count ?? 0) ? index - 1 : index
        guard let items = tabBar.items, itemIndex >= 0, itemIndex < items.count else {
            return
        }
        items[itemIndex].badgeColor = color
        items[itemIndex].badgeValue = text ?? ""
    }
    
    func removeDotAtTabBarItemIndex(index: Int) {
        let itemIndex = index >= (tabBar.items?.count ?? 0) ? index - 1 : index
        guard let items = tabBar.items, itemIndex >= 0, itemIndex < items.count else {
            return
        }
        items[itemIndex].badgeValue = nil
    }
}
