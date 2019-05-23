//
//  ShareCardViewController.swift
//  yard
//
//  Created by wen on 2019/1/6.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class ShareViewController: BaseViewController {

    var scrollView: UIScrollView!
    var contentView: UIView!
    
    var shareTitle: String = ""
    var shareDescription: String = ""
    
    var background: UIColor = UIColor.fromHexString("d9d6df").to(target: .white, ratio: 0.4)
    
    var shareCollectView: ShareButtonCollectionView!
    var shareItems = [
        ShareButtonDataItem(title: "微信", target: .Weixin, color: Theme.textColor.green, image: UIImage(named: "wx_128")),
        ShareButtonDataItem(title: "朋友圈", target: .WeixinTimeline, color: Theme.textColor.green, image: UIImage(named: "wxtl_128")),
        ShareButtonDataItem(title: "微博", target: .Weibo, color: Theme.color.red, image: UIImage(named: "weibo_128")),
        ShareButtonDataItem(title: "QQ", target: .QQ, color: Theme.color.blue, image: UIImage(named: "qq_128")),
        ShareButtonDataItem(title: "QQ空间", target: .QQZone, color: Theme.color.yellow, image: UIImage(named: "qqzone_128")),
        ShareButtonDataItem(title: "保存图片", target: .Download, color: Theme.color.background, image: nil),
        ShareButtonDataItem(title: "更多", target: .More, color: Theme.color.background, image: nil)
    ]
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
    }
    
    override func goBack() {
        self.dismiss(animated: true, completion: nil)
    }
    
    func initView() {
        title = title ?? "分享"
        initNavigationBar()
        Shaper.addCloseButton(navigationBar, action: #selector(goBack))
//        navigationBar.titleTextAttributes = [
//            NSAttributedString.Key.foregroundColor: Theme.textColor.white,
//            NSAttributedString.Key.font: Theme.font.medium.withSize(17)
//        ]
//        navigationBar.barTintColor = Theme.color.black
//        navigationBar.tintColor = Theme.color.white
//        backButton?.tintColor = Theme.color.white
//        view.backgroundColor = Theme.color.black
        
        shareCollectView = ShareButtonCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 80))
        shareCollectView.contentInset = UIEdgeInsets(top: 24, left: 16, bottom: 0, right: 16)
        view.addSubview(shareCollectView)
        shareCollectView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.bottom.equalToSuperview().inset( -shareCollectView.frame.height )
            make.trailing.equalToSuperview()
            make.height.equalTo(shareCollectView.frame.height + 24)
        }
//        shareCollectView.theme = .dark
        shareCollectView.data = shareItems
        shareCollectView.didSelected = shareDidSelected
        
        scrollView = UIScrollView()
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(shareCollectView.snp.top)
        }
        scrollView.backgroundColor = background
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
            make.centerX.equalToSuperview()
            make.height.equalTo(view.frame.height - Consts.height.navigationBar)
        }
        contentView.backgroundColor = background
    }

    func showShare(delay: Double = 0) {
        if delay == 0 {
            shareCollectView.snp.updateConstraints { (make) in
                make.bottom.equalToSuperview().inset(24)
            }
            UIView.animate(withDuration: 0.2) {
                self.view.layoutIfNeeded()
            }
        } else {
            _ = Utils.setTimeout(delay) {
                self.showShare()
            }
        }
    }
    
    func shareDidSelected(_ data: ShareButtonDataItem) {
        let image = getShareImage()
        if data.target == .More {
            shareMore(image: image!)
        } else if data.target == .Download {
            UIImageWriteToSavedPhotosAlbum(image!, self, #selector(imageDidSave(_:didFinishSavingWithError:contextInfo:)), nil)
        }
        Share.share(target: data.target, title: shareTitle, image: image, desc: shareDescription) { completed -> Void in
            if completed {
                self.toast(message: "分享成功")
                self.goBack()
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
            toast(message: "保存失败")
        } else {
            toast(message: "保存成功")
            self.goBack()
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
                    self.goBack()
                }
            }
        }
        present(activityView, animated: true, completion: nil)
    }
}
