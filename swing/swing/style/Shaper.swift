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
import SwiftIcons
import LCActionSheet
import Haneke
import URefresher

class Shaper {
    
    static func setDefaultNavigationBar(bar: DefaultNavigationBar, title: String = "") {
        bar.pushItem(DefaultNavigationItem(title: title), animated: false)
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: Theme.textColor.navigation,
            .font: Theme.font.medium.withSize(17)
        ]

        if #available(iOS 26.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.titleTextAttributes = titleAttributes
            bar.standardAppearance = appearance
            bar.scrollEdgeAppearance = appearance
            bar.compactAppearance = appearance
            bar.isTranslucent = true
            bar.tintColor = Theme.textColor.b1
        } else {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = Theme.color.content
            appearance.shadowColor = .clear
            appearance.titleTextAttributes = titleAttributes
            bar.standardAppearance = appearance
            bar.scrollEdgeAppearance = appearance
            bar.compactAppearance = appearance
            bar.titleTextAttributes = titleAttributes
            bar.barTintColor = Theme.color.content
            bar.tintColor = Theme.color.tint
            bar.isTranslucent = false
            self.addDefaultNavigationBarShadow(bar)
        }
    }
    
    static func addDefaultNavigationBarShadow(_ bar: DefaultNavigationBar) {
        if #available(iOS 26.0, *) {
            return
        }
        let height: CGFloat = 0.4
        let color = Theme.color.separator.dark.cgColor
        let imageRect = CGRect(x: 0, y: 0, width: bar.frame.width, height: height)
        UIGraphicsBeginImageContext(imageRect.size)
        let context = UIGraphicsGetCurrentContext()!
        
        context.move(to: CGPoint(x: 0, y: 0))
        context.addLine(to: CGPoint(x: bar.frame.width, y: 0))
        context.setLineWidth(height)
        context.setStrokeColor(color)
        context.strokePath()
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        bar.shadowImage = image
        bar.shadowImage = UIImage()
    }
    
    static func addDefaultNavigationBar(view: UIView, title: String = "") -> DefaultNavigationBar {
        let navigationBar = DefaultNavigationBar(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: Consts.height.navigationContent))

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            if #available(iOS 26.0, *) {
                make.height.greaterThanOrEqualTo(Consts.height.navigationContent)
            } else {
                make.height.equalTo(Consts.height.navigationContent)
            }
        }
        
        self.setDefaultNavigationBar(bar: navigationBar, title: title)
        if #available(iOS 26.0, *) {
            navigationBar.clipsToBounds = false
            navigationBar.layer.zPosition = 1
        }
        return navigationBar
    }
    
    static func setNavigationBarClear(_ navigationBar: UINavigationBar, titleColor: UIColor? = nil) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [
            .foregroundColor: titleColor ?? Theme.textColor.navigation,
            .font: Theme.font.medium.withSize(17)
        ]
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.isTranslucent = true
        if #unavailable(iOS 26.0) {
            navigationBar.barTintColor = .clear
            navigationBar.setBackgroundImage(UIImage(), for: .default)
            navigationBar.shadowImage = UIImage()
        }
    }
    
    @discardableResult
    static func addBackButton(_ navigationBar: UINavigationBar, action: Selector? = nil) -> UIBarButtonItem {
        let backButton = createBackButton(action: action)
        navigationBar.topItem?.leftBarButtonItem = backButton
        return backButton
    }
    
    static func createBackButton(action: Selector? = nil) -> UIBarButtonItem {
        let image = self.createBackButtonImage(size: CGSize(width: 36, height: 36))
        let backButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        backButton.tintColor = Theme.textColor.b1
        backButton.action = action
        
        return backButton
    }
    
    static func createBackButtonImage(size: CGSize) -> UIImage {
        let iconImage = UIImage.init(icon: .ionicons(.iosArrowLeft), size: size, textColor: .red)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        let xOffset: CGFloat
        if #available(iOS 26.0, *) {
            xOffset = 0
        } else {
            xOffset = -12
        }
        iconImage.draw(in: CGRect(x: xOffset, y: 0, width: size.width, height: size.height))
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
    
    @discardableResult
    static func addCloseButton(_ navigationBar: UINavigationBar, action: Selector? = nil, isRight: Bool = false) -> UIBarButtonItem {
        let image = self.createCloseButtonImage(size: CGSize(width: 36, height: 36), isRight: isRight)
        let backButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        backButton.tintColor = Theme.textColor.b2
        if isRight {
            navigationBar.topItem?.rightBarButtonItem = backButton
        } else {
            navigationBar.topItem?.leftBarButtonItem = backButton
        }
        backButton.action = action
        
        return backButton
    }
    
    @discardableResult
    static func addMoreButton(_ navigationBar: UINavigationBar, action: Selector? = nil) -> UIBarButtonItem {
        let image = UIImage.ionicon(with: .iosMore, textColor: UIColor.orange, size: CGSize(width: 30, height: 30))
        let moreButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        moreButton.tintColor = Theme.textColor.b2
        navigationBar.topItem?.rightBarButtonItem = moreButton
        moreButton.action = action
        
        return moreButton
    }
    
    static func createCloseButtonImage(size: CGSize, isRight: Bool = false) -> UIImage {
        let xOffset: CGFloat
        if #available(iOS 26.0, *) {
            xOffset = 0
        } else {
            xOffset = isRight ? 8 : -8
        }
        return createBarButtonImage(size: size, icon: .iosClose, x: xOffset)
    }
    
    static func createBarButtonImage(size: CGSize, icon: Ionicons, x: CGFloat = 0) -> UIImage {
        let iconImage = UIImage.ionicon(with: icon, textColor: UIColor.orange, size: size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        iconImage.draw(in: CGRect(x: x, y: 0, width: size.width, height: size.height))
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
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
    
    static func setTableView(_ tableView: UITableView) {
        tableView.separatorColor = Theme.color.separator.dark
        tableView.backgroundColor = Theme.color.content
    }
    
    static func setTableViewCell(_ cell: UITableViewCell) {
        cell.backgroundColor = Theme.color.content
        let selectedView = UIView()
        selectedView.backgroundColor = Theme.color.selected
        cell.selectedBackgroundView = selectedView
    }
    
    @discardableResult
    static func addTopShadowView(view: UIView) -> UIView {
        let shadowView = createShadowView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalToSuperview().offset(0)
        }
        shadowView.backgroundColor = Theme.color.content
        
//        let lineView = UIView()
//        shadowView.addSubview(lineView)
//        lineView.snp.makeConstraints { (make) in
//            make.leading.equalToSuperview()
//            make.trailing.equalToSuperview()
//            make.top.equalToSuperview()
//            make.height.equalTo(0.6)
//        }
//        lineView.backgroundColor = Theme.color.lightGrayBorder
        
        return shadowView
    }
    
    static func setImage(imageView: UIImageView, url: String, setNilBefore: Bool = true) {
        if setNilBefore { imageView.image = nil }
        
        if let url = URL(string: url) {
//            Shared.imageCache.fetch(URL: url).onSuccess { (image) in
//                imageView.image = image
//            }
            imageView.hnk_setImageFromURL(url)
        } else {
            imageView.image = nil
        }
    }
    
    static func setImageColor(image: UIImage?, color: UIColor) -> UIImage? {
        return image?.maskWithColor(color: color)?.withRenderingMode(.alwaysOriginal)
    }
    
//    static func createActionSheet(title: String, buttons: [String], didSelected: ((_ index: Int) -> Void)? = nil, color: UIColor? = nil) -> LCActionSheet {
//        let sheet = LCActionSheet(title: title, cancelButtonTitle: "取消", clicked: { (actionSheet, buttonIndex) in
//            var index = buttonIndex
//            if buttonIndex == actionSheet.cancelButtonIndex {
//                index = 0
//            }
//            if let d = didSelected {
//                d(index)
//            }
//
//        }, otherButtonTitleArray: buttons)
//        sheet.buttonColor = color ?? Theme.textColor.black
//        sheet.cancelButtonColor = Theme.textColor.black
//        sheet.destructiveButtonBgColor = Theme.color.selected
//        return sheet
//    }
    
    @discardableResult
    static func createActionSheet(controller: UIViewController, title: String, buttons: [String], didSelected: ((_ index: Int) -> Void)? = nil, style: UIAlertAction.Style = .default) -> UIAlertController {
        let alertController = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)
        
        for (index, item) in buttons.enumerated() {
            let OKAction = UIAlertAction(title: item, style: style) {
                action in
                didSelected?(index + 1)
            }
            alertController.addAction(OKAction)
        }
        
        let cancelAction = UIAlertAction(title: "取消", style: .cancel) {
            action in
            didSelected?(0)
        }
        alertController.view.tintColor = UIView().tintColor
        alertController.addAction(cancelAction)
        
        controller.present(alertController, animated: true, completion: nil)
        
        return alertController
    }
    
    static func renderShadow(view: UIView) {
        let shadowView = createShadowView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(10)
        }
        shadowView.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        view.sendSubviewToBack(shadowView)
    }
    
    static func createShadowView() -> UIView {
        let shadowView = UIView()
        shadowView.backgroundColor = Theme.color.content
        shadowView.layer.shadowColor = Theme.color.shadow.cgColor
        shadowView.layer.shadowRadius = 8
        shadowView.layer.shadowOpacity = 1
        return shadowView
    }
    
    static func createRefresherAnimator() -> URefresherArticleAnimator {
        let animator = URefresherArticleAnimator(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: 48))
        animator.wrap.removeFromSuperview()
        animator.bars.removeAll()
        animator.barColor = Theme.color.tint
        animator.render()
        return animator
    }
    
    @discardableResult
    static func presentLoginViewIfNeed(controller: UIViewController?) -> Bool {
        if AuthServive.user != nil {
            return true
        } else {
            LoginViewController.present()
            return false
        }
    }
}

extension UITableView {
    
    @discardableResult
    func addEmptyLabel(text: String = "没有数据~", y: CGFloat = 40) -> UILabel {
        let label = UILabel()
        addSubview(label)
        
        let centerX = NSLayoutConstraint(item: label, attribute: .centerX, relatedBy: .equal, toItem: self, attribute: .centerX, multiplier: 1, constant: 0)
        var top: NSLayoutConstraint!
        if let header = tableHeaderView {
            top = NSLayoutConstraint(item: label, attribute: .top, relatedBy: .equal, toItem: header, attribute: .bottom, multiplier: 1, constant: y)
        } else {
            top = NSLayoutConstraint(item: label, attribute: .top, relatedBy: .equal, toItem: self, attribute: .top, multiplier: 1, constant: -y)
        }
        
        label.translatesAutoresizingMaskIntoConstraints = false
        addConstraints([centerX, top])
        
        label.font = Theme.font.text.withSize(12)
        label.textColor = Theme.textColor.w2
        label.text = text
        label.textAlignment = .center
        
        label.tag = 1998
        label.isHidden = true
        
        return label
    }
    
    func showEmptyLabel(text: String = "没有数据~", y: CGFloat = 40) {
        for sub in subviews {
            if sub.tag == 1998 {
                sub.isHidden = false
                return
            }
        }
        
        let label = addEmptyLabel(text: text, y: y)
        label.isHidden = false
    }
    
    func hideEmptyLabel() {
        for sub in subviews {
            if sub.tag == 1998 {
                sub.isHidden = true
                return
            }
        }
    }
}


//private let loadingViewTag: Int = 1887

//extension UIView {
//
//    @discardableResult
//    func addLoadingView(cover: UIView? = nil) -> (component: UIView, spin: UIActivityIndicatorView) {
//        let widget = createSpinView()
//        widget.spin.color = Theme.color.loading
//
//        addSubview(widget.component)
//        let cover: UIView = cover ?? self
//        widget.component.snp.makeConstraints { (make) in
//            make.edges.equalTo(cover)
//            if let _ = cover as? UITableView {
//                make.center.equalTo(cover)
//            }
//        }
//
//        widget.spin.snp.makeConstraints { (make) in
//            make.centerX.equalToSuperview()
//            make.top.equalToSuperview().inset(80)
//            make.width.equalTo(widget.spin.frame.width)
//            make.height.equalTo(widget.spin.frame.height)
//        }
//
//        widget.component.tag = loadingViewTag
//        return widget
//    }
//
//    func showLoadingView(cover: UIView? = nil) {
//        for sub in subviews {
//            if sub.tag == loadingViewTag, let ai = sub.subviews.first as? UIActivityIndicatorView {
//                toggleSpinView((sub, ai), visible: true)
//                return
//            }
//        }
//
//        let spin = addLoadingView(cover: cover)
//        toggleSpinView(spin, visible: true)
//    }
//
//    func hideLoadingView() {
//        for sub in subviews {
//            if sub.tag == loadingViewTag, let ai = sub.subviews.first as? UIActivityIndicatorView {
//                toggleSpinView((sub, ai), visible: false)
//                return
//            }
//        }
//    }
//}

extension UIImage {
    
    func maskWithColor(color: UIColor) -> UIImage? {
        let maskImage = cgImage!
        
        let width = size.width * UIScreen.main.scale
        let height = size.height * UIScreen.main.scale
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace, bitmapInfo: bitmapInfo.rawValue)!
        
        context.clip(to: bounds, mask: maskImage)
        context.setFillColor(color.cgColor)
        context.fill(bounds)
        
        if let cgImage = context.makeImage() {
            let coloredImage = UIImage(cgImage: cgImage)
            let rect = CGRect(x: 0, y: 0, width: size.width, height: size.height)
            UIGraphicsBeginImageContextWithOptions(size, false, UIScreen.main.scale)
            coloredImage.draw(in: rect)
            let result = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return result
        } else {
            return nil
        }
    }
    
}

