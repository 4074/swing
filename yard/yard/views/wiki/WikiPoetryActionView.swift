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

    var controller: UIViewController?
    var actionView: ActionView?
    var shadowView: UIView?
    var didSelected: ((_ key: String) -> Void)?
    var keys: [String] = ["share", "favorite", "like", "comment"]
    let size = CGSize(width: 20, height: 20)
    var color = Theme.textColor.b2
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
        super.init(frame: CGRect(x: 0, y: 0, width: DeviceInfo.resolution.width, height: Consts.height.tabBar))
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
        shadowView = Shaper.addTopShadowView(view: self)

        actionView = ActionView(frame: self.bounds, items: getItems())
        self.addSubview(actionView!)
        actionView!.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        for item in actionView!.itemViews {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            item.view.addGestureRecognizer(tap)
        }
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
        if #available(iOS 12.0, *) {
            if let prev = previousTraitCollection, prev.userInterfaceStyle != traitCollection.userInterfaceStyle {
                color = UIColor.fromHexString(color.toHexString())
                shadowView?.layer.shadowColor = Theme.color.shadow.cgColor
                renderImages()
            }
        } else {
            // Fallback on earlier versions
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
