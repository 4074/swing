//
//  WikiPoetryCardViewController.swift
//  yard
//
//  Created by wen on 2019/1/30.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryCardViewController: BaseViewController {

    var poetry: WikiPoetry!
    
    var scrollView: UIScrollView!
    var contentView: UIView!
    var styleView: UIView!
    
    var cardView: UIView!
    
    var poetryContentView: WikiPoetryContentView!
    var logoView: LogoView!
    
    var background: UIColor = UIColor.fromHexString("d9d6df").to(target: .white, ratio: 0.4)
    var shareButtonView: ShareButtonView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    func initView() {
        title = "分享诗词"
        initNavigationBar()
//        Shaper.setNavigationBarClear(navigationBar)
//        Shaper.addDefaultNavigationBarShadow(navigationBar)
        Shaper.addCloseButton(navigationBar, action: #selector(goBack))
        
        let image = Shaper.createBarButtonImage(size: CGSize(width: 24, height: 24), icon: .iosShareOutline)
        let shareButton = UIBarButtonItem(image: image, style: .plain, target: nil, action: nil)
        shareButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = shareButton
        shareButton.action = #selector(share)
        
        view.backgroundColor = background
        
        styleView = UIView()
        view.addSubview(styleView)
        styleView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(120)
        }
        styleView.backgroundColor = Theme.color.content
//        let s = Shaper.addTopShadowView(view: styleView)
//        s.layer.shadowOpacity = 0.6
        
        
        scrollView = UIScrollView()
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(styleView.snp.top)
        }
        
        contentView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 560))
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
            make.centerX.equalToSuperview()
            make.height.equalTo(contentView.frame.height)
        }
        contentView.backgroundColor = background
        
        let avatarView = AvatarNameView(avatar: AuthServive.user!.avatar, name: AuthServive.user!.username, avatarSize: 20, fontSize: 14, spacing: 8)
        contentView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(32)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.nameLabel.font = Theme.font.medium.withSize(14)
        avatarView.nameLabel.textColor = Theme.textColor.black
//        height += 16 + avatarView.frame.height
        
        let dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.thin.withSize(12)
        dateLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        dateLabel.text = Utils.getDateText(time: Int(Date().timeIntervalSince1970 * 1000), format: "yyyy/M/d")
        
        let descLabel = UILabel()
        contentView.addSubview(descLabel)
        descLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarView)
            make.top.equalTo(avatarView.snp.bottom).offset(16)
        }
        descLabel.font = Theme.font.thin.withSize(14)
        descLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        descLabel.text = "觉得这" + (poetry.content.genre == .文 ? "篇" : "首") + poetry.content.genre.rawValue + "值得分享"
        
        cardView = UIView()
        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(descLabel.snp.bottom).offset(32)
            make.height.equalTo(360)
        }
        cardView.backgroundColor = Theme.color.content
        
        cardView.layer.shadowColor = Theme.color.black.cgColor
        cardView.layer.shadowRadius = 16
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = .zero
        cardView.layer.roundCornersWithShadow(radius: 8)
        
        poetryContentView = WikiPoetryContentView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 64, height: 0))
        poetryContentView.dataSource = poetry.content
        poetryContentView.renderView()
        cardView.addSubview(poetryContentView)
        poetryContentView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(32)
            make.width.equalTo(poetryContentView.frame.width)
            make.height.equalTo(poetryContentView.frame.height)
        }
        
        logoView = LogoView()
        logoView.logoColor = Theme.color.tint
        logoView.logoLabelColor = Theme.textColor.white
        logoView.titleColor = Theme.textColor.black
        logoView.render()
        cardView.addSubview(logoView)
        logoView.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(32)
            make.bottom.equalToSuperview().inset(32)
            make.width.equalTo(logoView.frame.width)
            make.height.equalTo(logoView.frame.height)
        }
        
        let slonganLabel = UILabel()
        contentView.addSubview(slonganLabel)
        slonganLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(cardView.snp.bottom).offset(32)
        }
        slonganLabel.font = Theme.font.thin.withSize(14)
        slonganLabel.textColor = Theme.textColor.gray.withAlphaComponent(0.6)
        slonganLabel.text = "总有一首 · 在你心间"
    }
    
    @objc
    func share() {
        if shareButtonView == nil {
            shareButtonView = ShareButtonView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height))
            view.addSubview(shareButtonView!)
            shareButtonView!.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.top.equalToSuperview()
                make.bottom.equalToSuperview()
            }
            shareButtonView!.didSelected = shareDidSelected
        }
        
        shareButtonView!.show()
    }
    
    func shareDidSelected(_ data: ShareButtonDataItem) {
        let image = getShareImage()
        if data.target == .More {
            shareMore(image: image!)
        } else if data.target == .Download {
            UIImageWriteToSavedPhotosAlbum(image!, self, #selector(imageDidSave(_:didFinishSavingWithError:contextInfo:)), nil)
        }
        Share.share(target: data.target, title: poetry.content.title, image: image, desc: poetry.content.description) { completed -> Void in
            if completed {
                self.toast(message: "分享成功")
                self.shareButtonView!.hide()
            } else {
                self.toast(message: "分享失败", type: .error)
            }
        }
    }
    
    func getShareImage() -> UIImage? {
        let bounds = contentView.bounds
        UIGraphicsBeginImageContextWithOptions(bounds.size, true, UIScreen.main.scale)
        contentView.drawHierarchy(in: bounds, afterScreenUpdates: false)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
    
    @objc func imageDidSave(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print(error)
            toast(message: "保存失败", type: .error)
        } else {
            toast(message: "保存成功")
            shareButtonView!.hide()
        }
    }
    
    func shareMore(image: UIImage) {
        let activityView = UIActivityViewController(activityItems: [image], applicationActivities: [])
        activityView.completionWithItemsHandler = { (type: UIActivity.ActivityType?, completed: Bool, returnedItems: [Any]?, error: Error?) -> Void in
            if completed {
                if let error = error {
                    print(error)
                    self.toast(message: "分享失败", type: .error)
                } else {
                    self.toast(message: "分享成功")
                }
                self.shareButtonView!.hide()
            }
        }
        present(activityView, animated: true, completion: nil)
    }
    
    
    override func goBack() {
        self.dismiss(animated: true, completion: nil)
    }
}
