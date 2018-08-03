//
//  WikiPoetryDetailViewController.swift
//  yard
//
//  Created by wen on 2018/3/21.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryDetailViewController: BaseViewController {

    var moreButton: UIBarButtonItem!
    var scrollView: UIScrollView!
    var contentView: UIView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var poetry: WikiPoetrySummaryItem!
    var dataSource: WikiPoetry!
    
    var poetryContentView: WikiPoetryContentView!
    var descriptionTab: UTabColorControl!
    var descriptionTabs = [String]()
    var descriptionView: UIView!
    var descriptionTextViews = [UITextView]()
    
    var actionView: WikiPoetryActionView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadData()
    }

    func initView() {
        view.backgroundColor = Theme.color.grayBackground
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
        
    }
    
    func loadData() {
        scrollView.toggleSpinView(spinView, visible: true)
        WikiService.loadPoetryDetail(poetry).then{ result -> Void in
            self.dataSource = result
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
        actionView.didSelected = handleAction
        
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
            make.top.equalTo(poetryContentView.snp.bottom).offset(12)
            make.height.equalTo(400)
        }
        descriptionView.backgroundColor = Theme.color.white
        
        descriptionTabs = getTabs(poetry: dataSource.content)
        descriptionTab = UTabColorControl(items: descriptionTabs)
        descriptionView.addSubview(descriptionTab)
        descriptionTab.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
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
        toggleDescriptionTextView()
    }
    
    func handleAction(_ key: String) {
        print(key)
        switch key {
        case "like":
            likePoetry()
            break
        default:
            break
        }
    }
    
    func likePoetry() {
        _ = WikiService.likePoetry(uid: AuthServive.user!.id, pid: dataSource.content.id, like: !dataSource.action.like)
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
            descriptionHeight = descriptionTextViews[descriptionTab.selectedIndex].frame.height + 32 + 12 + 32
        }
        
        height += descriptionHeight
        height += 12
        descriptionView.snp.updateConstraints { (make) in
            make.height.equalTo(descriptionHeight)
        }
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(max(scrollView.frame.height, height))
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
}

extension WikiPoetryDetailViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let y = scrollView.contentOffset.y
        
        let title = y > 20 ? dataSource.content.title : ""
        if navigationBar.topItem?.title != title {
            navigationBar.topItem?.title = title
        }
        
        let opacity: Float = y > 20 ? 0 : 1
        poetryContentView.titleLabel.layer.opacity = opacity
    }
}

