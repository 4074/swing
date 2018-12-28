//
//  WikiPoetryDetailViewController.swift
//  yard
//
//  Created by wen on 2018/3/21.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import LCActionSheet

class WikiPoetryDetailViewController: InputEditorViewController {

    var moreButton: UIBarButtonItem!
    var scrollView: UIScrollView!
    var contentView: UIView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var poetry: WikiPoetrySummaryItem!
    var readDuration: Int = 0
    var readStartAt: Date?
    
    var dataSource: WikiPoetry!
    var dataDidLoad: Bool = false {
        didSet {
            readStartAt = Date()
            shouldListenKeyboard = dataDidLoad
        }
    }
    
    var poetryContentView: WikiPoetryContentView!
    var descriptionTab: UTabColorControl!
    var descriptionTabs = [String]()
    var descriptionView: UIView!
    var descriptionTextViews = [UITextView]()
    
    var authorView: PoetryDetailAuthorView!
    
    var actionView: WikiPoetryActionView!
    
    var likeListView: WikiLikeListView!
    var commentListView: WikiCommentListView!
    var shareButtonView: ShareButtonView?
    
    var actionSheet: LCActionSheet?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if dataDidLoad {
            readStartAt = Date()
        }
        listen()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        unlisten()
        
        if let d = readStartAt {
            readDuration += Int(Date().timeIntervalSince(d))
        }
        
        if dataDidLoad, let user = AuthServive.user, let id = dataSource.readHistoryId, readDuration > 0 {
            WikiService.readEnd(uid: user.id, hid: id, duration: readDuration)
        }
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleNotification(sender:)), name: NSNotification.Name.UIApplicationDidEnterBackground, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleNotification(sender:)), name: NSNotification.Name.UIApplicationWillEnterForeground, object: nil)
    }
    
    func unlisten() {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc
    func handleNotification(sender: Notification) {
        if sender.name == NSNotification.Name.UIApplicationDidEnterBackground {
            if let d = readStartAt {
                readDuration += Int(Date().timeIntervalSince(d))
                readStartAt = nil
            }
        } else if sender.name == NSNotification.Name.UIApplicationWillEnterForeground {
            if dataDidLoad {
                readStartAt = Date()
            }
        }
    }
    
    func initView() {
        initNavigationBar()
        
        let moreImage = UIImage.ionicon(with: .iosMore, textColor: UIColor.orange, size: CGSize(width: 30, height: 30))
        moreButton = UIBarButtonItem(image: moreImage, style: .plain, target: self, action: #selector(handleMore))
        moreButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = moreButton
        
        scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar - Consts.height.tabBar))
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview().inset(Consts.height.tabBar)
        }
        scrollView.delegate = self
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerX.equalTo(scrollView)
            make.height.equalTo(scrollView.frame.height + 1)
        }
        
        spinView = Shaper.createSpinView(view: scrollView)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
    }
    
    @objc
    func handleMore() {
        if actionSheet == nil {
            actionSheet = Shaper.createActionSheet(title: "", buttons: ["勘误"], didSelected: {index in
                
                if index == 1 {
                    let controller = ModifyListViewController()
                    controller.params = ["pid": self.poetry.id]
                    controller.poetry = self.poetry
                    self.navigationController?.pushViewController(controller, animated: true)
                }
                
            })
        }
        
        actionSheet!.show()
    }
    
    func loadData() {
        scrollView.toggleSpinView(spinView, visible: true)
        WikiService.loadPoetryDetail(poetry).then{ result -> Void in
            self.dataSource = result
            self.dataDidLoad = true
            self.renderView()
        }.always {
            self.scrollView.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView() {
        actionView = WikiPoetryActionView(poetry: dataSource)
        view.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(actionView.frame.height)
        }
        actionView.controller = self
        actionView.didSelected = handleAction
        
        initEditor(y: view.frame.height - actionView.frame.height)
        
        renderContentView()
        
        authorView = PoetryDetailAuthorView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 0))
        authorView.attributes = getTextAttributes(textView: authorView.textView)
        authorView.controller = self
        authorView.render(data: dataSource.author)
        contentView.addSubview(authorView)
        authorView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(descriptionView.snp.bottom).offset(24)
            make.height.equalTo(authorView.frame.height)
        }
        
        likeListView = WikiLikeListView(width: view.frame.width - 32, likes: dataSource.info.likes)
        contentView.addSubview(likeListView)
        likeListView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(authorView.snp.bottom).offset(16)
            make.height.equalTo(likeListView.frame.height)
        }
        
        commentListView = WikiCommentListView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 80))
        commentListView.dataSource = dataSource.info.comments
        commentListView.frame = CGRect(x: 0, y: 0, width: view.frame.width - 32, height: commentListView.getHeight())
        contentView.addSubview(commentListView)
        commentListView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(likeListView.snp.bottom)
            make.height.equalTo(commentListView.frame.height)
        }
        
        view.bringSubview(toFront: inputEditorMaskView)
        view.bringSubview(toFront: inputEditor)
        view.bringSubview(toFront: actionView)
        toggleDescriptionTextView()
    }
    
    func renderContentView() {
        poetryContentView = WikiPoetryContentView(poetry: dataSource.content)
        poetryContentView.backgroundColor = Theme.color.white
        contentView.addSubview(poetryContentView)
        poetryContentView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(poetryContentView.frame.width)
            make.height.equalTo(poetryContentView.frame.height)
        }
        
        descriptionView = UIView()
        contentView.addSubview(descriptionView)
        descriptionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(poetryContentView.snp.bottom).offset(0)
            make.height.equalTo(400)
        }
        descriptionView.backgroundColor = Theme.color.white
        
        descriptionTabs = getTabs(poetry: dataSource.content)
        descriptionTab = UTabColorControl(items: descriptionTabs)
        descriptionView.addSubview(descriptionTab)
        descriptionTab.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(32)
        }
        descriptionTab.addTarget(self, action: #selector(self.toggleDescriptionTextView), for: .valueChanged)
        
        for t in descriptionTabs {
            let textView = UITextView()
            var text = [String]()
            
            if t == "译文" {
                text = dataSource.content.translate
            } else if t == "赏析" {
                text = dataSource.content.appreciation
            } else if t == "背景" {
                text = dataSource.content.background
            }
            
            textView.setFont(Theme.font.text.withSize(14))
            textView.setTextColor(Theme.textColor.black)
            textView.textContainerInset = .zero
            textView.contentInset = .zero
            textView.textContainer.lineFragmentPadding = 0
            
            let textAttributes = getTextAttributes(textView: textView)
            
            textView.attributedText = NSAttributedString(string: text.joined(separator: "\n"), attributes: textAttributes)
            textView.isEditable = false
            
            
            let textHeight = text.joined(separator: "\n").height(width: view.frame.width - 32, attributes: textAttributes)
            
            textView.frame = CGRect(x: 0, y: 0, width: view.frame.width - 32, height: textHeight)
            descriptionView.addSubview(textView)
            textView.snp.makeConstraints({ (make) in
                make.leading.equalToSuperview().inset(16)
                make.trailing.equalToSuperview().inset(16)
                make.top.equalTo(descriptionTab.snp.bottom).offset(12)
                make.height.equalTo(textHeight)
            })
            
            descriptionTextViews.append(textView)
        }
    }
    
    func handleAction(_ key: String) {
        print(key)
        switch key {
        case "like":
            likePoetry()
            break
        case "comment":
            displayEditor()
            break
        case "favorite":
            displayFavorite()
            break
        case "share":
            share()
            break
        default:
            break
        }
    }
    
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
    
    func getShareImage() -> UIImage? {
        let bounds = poetryContentView.bounds
        UIGraphicsBeginImageContextWithOptions(bounds.size, true, UIScreen.main.scale)
        poetryContentView.drawHierarchy(in: bounds, afterScreenUpdates: false)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
    
    func shareDidSelected(_ data: ShareButtonDataItem) {
        let image = getShareImage()
        if data.target == .More {
            shareMore(image: image!)
        } else if data.target == .Download {
            UIImageWriteToSavedPhotosAlbum(image!, self, #selector(imageDidSave(_:didFinishSavingWithError:contextInfo:)), nil)
        }
        Share.share(target: data.target, title: poetry.title, image: image, desc: poetry.description) { completed -> Void in
            if completed {
                self.displayToast(message: "分享成功")
                self.shareButtonView!.hide()
            } else {
                self.displayToast(message: "分享失败")
            }
        }
    }
    
    @objc func imageDidSave(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print(error)
            displayToast(message: "保存失败")
        } else {
            displayToast(message: "保存成功")
            shareButtonView!.hide()
        }
    }
    
    func shareMore(image: UIImage) {
        let activityView = UIActivityViewController(activityItems: [image], applicationActivities: [])
        activityView.completionWithItemsHandler = { (type: UIActivity.ActivityType?, completed: Bool, returnedItems: [Any]?, error: Error?) -> Void in
            if completed {
                if let error = error {
                    print(error)
                    self.displayToast(message: "分享失败")
                } else {
                    self.displayToast(message: "分享成功")
                }
                self.shareButtonView!.hide()
            }
        }
        present(activityView, animated: true, completion: nil)
    }
    
    func likePoetry() {
        UIImpactFeedbackGenerator().impactOccurred()
        actionView.like = !actionView.like
        dataSource.action.like = !dataSource.action.like
        actionView.likeCount += dataSource.action.like ? 1 : -1
        
        if let user = AuthServive.user {
            if dataSource.action.like {
                dataSource.info.likes.append(
                    UserLite(
                        id: user.id,
                        username: user.username,
                        avatar: user.avatar
                    )
                )
            } else {
                if let index = dataSource.info.likes.firstIndex(where: { (item) -> Bool in
                    return item.id == user.id
                }) {
                    dataSource.info.likes.remove(at: index)
                }
            }
            
            likeListView.renderView(likes: dataSource.info.likes)
        }
        
        _ = WikiService.likePoetry(uid: AuthServive.user!.id, pid: dataSource.content.id, like: dataSource.action.like)
    }
    
    func displayFavorite() {
        let controller = FavoriteSelectViewController()
        controller.pid = dataSource.content.id
        self.present(controller, animated: true, completion: nil)
    }
    
    func getTextAttributes(textView: UITextView) -> [NSAttributedStringKey : Any] {
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 8
        style.lineSpacing = 4
        
        return [
            NSAttributedStringKey.paragraphStyle: style,
            NSAttributedStringKey.font: textView.font!,
            NSAttributedStringKey.foregroundColor: textView.textColor!
        ]
    }
    
    func setContentHeight() {
        var height = poetryContentView.frame.height
        var descriptionHeight: CGFloat = 0
        if descriptionTextViews.count > 0 {
            descriptionHeight = descriptionTextViews[descriptionTab.selectedIndex].frame.height + 32 + 8
        }
        
        height += descriptionHeight
        
        height += 24
        height += authorView.frame.height
        
        height += 16
        height += likeListView.frame.height
        
        height += commentListView.frame.height
        
        height += 16
        
        descriptionView.snp.updateConstraints { (make) in
            make.height.equalTo(descriptionHeight)
        }
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(max(scrollView.frame.height + 1, height))
        }
    }
    
    @objc func toggleDescriptionTextView() {
        for (index, v) in descriptionTextViews.enumerated() {
            v.isHidden = index != descriptionTab.selectedIndex
        }
        
        setContentHeight()
    }
    
    func getTabs(poetry: WikiPoetryContent) -> [String] {
        var tabs = [String]()
        if !poetry.translate.isEmpty {
            tabs.append("译文")
        }
        if !poetry.appreciation.isEmpty {
            tabs.append("赏析")
        }
        if !poetry.background.isEmpty {
            tabs.append("背景")
        }
        
        return tabs
    }
    
    @objc override func handleKeyboardWillHide(notification: NSNotification) {
        inputEditor.frame.origin.y = view.frame.height - actionView.frame.height - inputEditor.frame.height
    }
    
    override func inputDidSend(_ text: String) {
        if let user = AuthServive.user {
            WikiService.commentPoetry(
                uid: user.id,
                pid: dataSource.content.id,
                content: text
                ).then{ comment -> Void in
                    self.inputEditor.textView.text = ""
                    self.displayToast(message: "发送成功")
                    self.updateComment(comment: comment)
                }.catch { (error) in
                    self.displayToast(message: "发送失败")
                }.always {
                    self.inputEditorMaskView.isHidden = true
            }
        }
    }
    
    func updateComment(comment: Comment) {
        dataSource.info.comments.append(
            comment
        )
        actionView.commentCount = dataSource.info.comments.count
        commentListView.dataSource = dataSource.info.comments
        let height = commentListView.getHeight()
        commentListView.frame = CGRect(x: commentListView.frame.minX, y: commentListView.frame.minY, width: commentListView.frame.width, height: height)
        commentListView.snp.updateConstraints { (make) in
            make.height.equalTo(height)
        }
        setContentHeight()
    }
}

extension WikiPoetryDetailViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        
        let title = y > 80 ? dataSource.content.title : ""
        if navigationBar.topItem?.title != title {
            navigationBar.topItem?.title = title
        }
        
        if dataDidLoad {
            let opacity: Float = y > 80 ? 0 : 1
            poetryContentView.titleLabel.layer.opacity = opacity
        }
        
        if dataDidLoad && inputEditor.textView.isFirstResponder {
            inputEditor.textView.resignFirstResponder()
        }
    }
}

