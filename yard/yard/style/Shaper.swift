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

class Shaper {
    static func setDefaultNavigationBar(bar: DefaultNavigationBar, title: String = "") {
        bar.pushItem(UINavigationItem(title: title), animated: false)
        bar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.textColor.navigation]
        bar.barTintColor = Theme.color.white
        bar.tintColor = Theme.color.tint
        bar.isTranslucent = false
        
        self.addDefaultNavigationBarShadow(bar)
    }
    
    static func addDefaultNavigationBarShadow(_ bar: DefaultNavigationBar) {
        let height: CGFloat = 0.4
        let color = Theme.color.darkBorder.cgColor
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
        let image = self.createBackButtonImage(size: CGSize(width: 36, height: 36))
        let backButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        backButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.leftBarButtonItem = backButton
        backButton.action = action
        
        return backButton
    }
    
    static func createBackButtonImage(size: CGSize) -> UIImage {
        let iconImage = UIImage.init(icon: .ionicons(.iosArrowLeft), size: size, textColor: .red)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        iconImage.draw(in: CGRect(x: -12, y: 0, width: size.width, height: size.height))
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
    
    static func addCloseButton(_ navigationBar: UINavigationBar, action: Selector? = nil) -> UIBarButtonItem {
        let image = self.createCloseButtonImage(size: CGSize(width: 36, height: 36))
        let backButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        backButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.leftBarButtonItem = backButton
        backButton.action = action
        
        return backButton
    }
    
    static func createCloseButtonImage(size: CGSize) -> UIImage {
        let iconImage = UIImage.ionicon(with: .iosClose, textColor: UIColor.orange, size: size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        iconImage.draw(in: CGRect(x: -8, y: 0, width: size.width, height: size.height))
        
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
    
    static func setCellSelectedView(_ cell: UITableViewCell) {
        let selectedView = UIView()
        selectedView.backgroundColor = Theme.color.grayBackgroundCellSelected
        cell.selectedBackgroundView = selectedView
    }
    
    static func createSpinView(view: UIView) -> (component: UIView, spin: UIActivityIndicatorView) {
        let spinView = view.createSpinView()
        spinView.spin.color = Theme.color.tint
        spinView.spin.frame = spinView.spin.frame.offsetBy(dx: 0, dy: 80 - (spinView.component.frame.height / 2))
        return spinView
    }
    
    @discardableResult
    static func addTopShadowView(view: UIView) -> UIView {
        let shadowView = UIView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalToSuperview().offset(-0.6)
        }
        shadowView.backgroundColor = .white
        shadowView.layer.shadowColor = Theme.color.lightGrayBorder.cgColor
        shadowView.layer.shadowRadius = 8
        shadowView.layer.shadowOpacity = 0.8
        
        let lineView = UIView()
        shadowView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(0.6)
        }
        lineView.backgroundColor = Theme.color.lightGrayBorder
        
        return shadowView
    }
    
    static func setImage(imageView: UIImageView, url: String, setNilBefore: Bool = true) {
        if setNilBefore { imageView.image = nil }
        
        if let url = URL(string: url) {
            imageView.hnk_setImageFromURL(url)
        } else {
            imageView.image = nil
        }
    }
    
    static func createActionSheet(title: String, buttons: [String], didSelected: ((_ index: Int) -> Void)? = nil, color: UIColor? = nil) -> LCActionSheet {
        let sheet = LCActionSheet(title: title, cancelButtonTitle: "取消", clicked: { (actionSheet, buttonIndex) in
            var index = buttonIndex
            if buttonIndex == actionSheet.cancelButtonIndex {
                index = 0
            }
            if let d = didSelected {
                d(index)
            }
            
        }, otherButtonTitleArray: buttons)
        sheet.buttonColor = color ?? Theme.textColor.black
        sheet.cancelButtonColor = Theme.textColor.black
        sheet.destructiveButtonBgColor = Theme.color.grayBackgroundCellSelected
        return sheet
    }
    
    static func renderShadow(view: UIView) {
        let shadowView = UIView()
        view.addSubview(shadowView)
        shadowView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-0.6)
            make.height.equalTo(10)
        }
        shadowView.backgroundColor = Theme.color.lightGrayBorder
        shadowView.layer.shadowColor = Theme.color.lightGrayBorder.cgColor
        shadowView.layer.shadowRadius = 8
        shadowView.layer.shadowOpacity = 1
        shadowView.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        view.sendSubview(toBack: shadowView)
    }
    
    static func setPickupBackground(view: UIView) {
        view.backgroundColor = Theme.color.white
//        let backgroundImageView = UIImageView()
//        view.addSubview(backgroundImageView)
//        backgroundImageView.snp.makeConstraints { (make) in
//            make.edges.equalToSuperview()
//        }
//        backgroundImageView.image = UIImage(named: "b")
//        backgroundImageView.backgroundColor = Theme.color.tint
    
//        let gradient = CAGradientLayer()
//        print(view.bounds)
//        gradient.frame = view.bounds
//        gradient.opacity = 0.6
//        gradient.colors = Theme.color.pickup.background
//        view.layer.insertSublayer(gradient, at: 0)
    }
}
