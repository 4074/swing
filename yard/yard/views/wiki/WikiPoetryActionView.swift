//
//  WikiPoetryActionView.swift
//  yard
//
//  Created by wen on 2018/8/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import IoniconsKit
import SwiftIconFont

class WikiPoetryActionView: UIView {

    var controller: UIViewController?
    var actionView: ActionView?
    var didSelected: ((_ key: String) -> Void)?
    var keys: [String] = ["comment", "like", "collect", "share"]
    let size = CGSize(width: 20, height: 20)
    let color = Theme.textColor.darkGray
    var like: Bool = false {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[1].image.image = getLikeImage()
            }
        }
    }
    var likeCount: Int = 0 {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[1].label.text = "喜欢 " + String(likeCount)
            }
        }
    }
    var commentCount: Int = 0 {
        didSet {
            if let actionView = actionView {
                actionView.itemViews[0].label.text = "评论 " + String(commentCount)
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
    
    func initView() {
        Shaper.addTopShadowView(view: self)
        
        var items: [(image: UIImage, title: String)] = []
        items.append((
            UIImage.ionicon(with: Ionicons.iosChatbubbleOutline, textColor: color, size: size),
            "评论 " + String(commentCount)
        ))
        items.append((
            getLikeImage(),
            "喜欢 " + String(likeCount)
        ))
        
        UIImage.ionicon(with: Ionicons.iosFolderOutline, textColor: color, size: size)
        items.append((
            
            UIImage(from: Fonts.ionicon, code: "ios-add", textColor: color, backgroundColor: .clear,  size: size),
            "收入诗单"
        ))
        items.append((
            UIImage.ionicon(with: Ionicons.iosUploadOutline, textColor: color, size: size),
            "分享"
        ))
        
        actionView = ActionView(frame: self.bounds, items: items)
        self.addSubview(actionView!)
        actionView!.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        for item in actionView!.itemViews {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            item.view.addGestureRecognizer(tap)
        }
    }
    
    @objc
    func handleTap(_ sender: UITapGestureRecognizer) {
        if AuthServive.user != nil {
            if let tag = sender.view?.tag, let d = didSelected {
                d(keys[tag])
            }
        } else {
            if let c = controller {
                c.present(LoginViewController(), animated: true, completion: nil)
            }
        }
    }
}
