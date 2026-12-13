//
//  WikiPoetryActionView.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import IoniconsKit

class WikiPoetryActionView: UIView {

    static let glassCapsuleHeight: CGFloat = 60
    static let glassHorizontalInset: CGFloat = 20

    static var preferredHeight: CGFloat {
        if #available(iOS 26.0, *) {
            return glassCapsuleHeight + max(Consts.height.bottomBar, 12)
        }
        return Consts.height.tabBar
    }

    var controller: UIViewController?
    var actionView: ActionView?
    var shadowView: UIView?
    var glassView: UIVisualEffectView?
    var didSelected: ((_ key: String) -> Void)?
    var keys: [String] = ["share", "favorite", "like", "comment"]
    let size = CGSize(width: 20, height: 20)
    var color: UIColor {
        if #available(iOS 26.0, *) {
            return Theme.textColor.b1
        }
        return Theme.textColor.b2
    }
    var like: Bool = false {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[2].image.image = getLikeImage()
            }
        }
    }
    var likeCount: Int = 0 {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[2].label.text = "喜欢 " + String(likeCount)
            }
        }
    }
    var commentCount: Int = 0 {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[3].label.text = "想法 " + String(commentCount)
            }
        }
    }
    
    init(poetry: WikiPoetry) {
        super.init(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: WikiPoetryActionView.preferredHeight))
        like = poetry.action.like
        likeCount = poetry.info.likes.count
        commentCount = poetry.info.comments.count
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func getLikeImage() -> UIImage {
        return !like ?
            UIImage.ionicon(with: Ionicons.iosHeartOutline, textColor: color, size: size)
            :
            UIImage.ionicon(with: Ionicons.iosHeart, textColor: Theme.textColor.red, size: size)
    }
    
    func getItems() -> [(image: UIImage, title: String)] {
        var items: [(image: UIImage, title: String)] = []
        
        items.append((
            UIImage.ionicon(with: Ionicons.iosOpenOutline, textColor: color, size: size),
            "分享"
        ))
        
        items.append((
            UIImage.ionicon(with: Ionicons.iosFolderOpenOutline, textColor: color, size: size),
            "收入诗单"
        ))
        
        items.append((
            getLikeImage(),
            "喜欢 " + String(likeCount)
        ))
        
        items.append((
            UIImage.ionicon(with: Ionicons.iosTextOutline, textColor: color, size: size),
            "想法 " + String(commentCount)
        ))
        
        return items
    }
    
    func initView() {
        if #available(iOS 26.0, *) {
            backgroundColor = .clear

            let glassEffect = UIGlassEffect(style: .regular)
            glassEffect.isInteractive = true
            let effectView = UIVisualEffectView(effect: glassEffect)
            effectView.cornerConfiguration = .capsule()
            glassView = effectView
            addSubview(effectView)

            let bottomOffset = max(Consts.height.bottomBar, 12)
            effectView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(WikiPoetryActionView.glassHorizontalInset)
                make.trailing.equalToSuperview().inset(WikiPoetryActionView.glassHorizontalInset)
                make.bottom.equalToSuperview().inset(bottomOffset)
                make.height.equalTo(WikiPoetryActionView.glassCapsuleHeight)
            }

            let contentWidth = max(0, bounds.width - WikiPoetryActionView.glassHorizontalInset * 2 - 24)
            let inner = ActionView(
                frame: CGRect(x: 0, y: 0, width: contentWidth, height: WikiPoetryActionView.glassCapsuleHeight),
                items: getItems(),
                isGlassStyle: true
            )
            actionView = inner
            effectView.contentView.addSubview(inner)
            inner.snp.makeConstraints { (make) in
                make.top.bottom.equalToSuperview()
                make.leading.trailing.equalToSuperview().inset(12)
            }
        } else {
            shadowView = Shaper.addTopShadowView(view: self)

            actionView = ActionView(frame: self.bounds, items: getItems())
            self.addSubview(actionView!)
            actionView!.snp.makeConstraints { (make) in
                make.edges.equalToSuperview()
            }
        }
        
        for item in actionView!.itemViews {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            item.view.addGestureRecognizer(tap)
        }
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if #available(iOS 26.0, *), let glassView = glassView {
            let converted = convert(point, to: glassView)
            if !glassView.bounds.contains(converted) {
                return nil
            }
        }
        return super.hitTest(point, with: event)
    }
    
    func renderImages() {
        let items = getItems()
        
        if let actionView = actionView {
            for (i, v) in actionView.itemViews.enumerated() {
                v.image.image = items[i].image
            }
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
            shadowView?.layer.shadowColor = Theme.color.shadow.cgColor
            renderImages()
        }
    }
    
    @objc
    func handleTap(_ sender: UITapGestureRecognizer) {
        if let tag = sender.view?.tag, let d = didSelected {
            let key = keys[tag]
            if Shaper.presentLoginViewIfNeed(controller: controller) {
                d(key)
            }
        }
    }
}
