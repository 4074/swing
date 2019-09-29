//
//  DiscoverHeadPoetryViewController.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverHeadPoetryViewController: BaseViewController {

    var application: DiscoverApplication!
    var scrollView: TouchThroughScrollView!
    var contentView: UIView!
    
    var shareButton: UIBarButtonItem!
    
    var poetryView: UIView!
    var poetryTextView: UITextView!
    var poetryErrorView: UIView!
    var poetryMinHeight: CGFloat = 167
    
    var editorView: UIView!
    var keywordField: UITextField!
    var formatSelector: FlatSelector!
    var styleSelector: FlatSelector!
    
    var changeButton: UIButton!
    var doneButton: UIButton!
    
    var formatData: FlatSelectorData!
    var styleData: FlatSelectorData!
    var params = [String: String]()
    
    var poetrys = [[String]]()
    var poetryIndex: Int = 0
    
    let keywordMaxLength: Int = 8
    
    override func viewDidLoad() {
        super.viewDidLoad()
        formatData = FlatSelectorData(
            key: "format",
            title: "格式",
            data: [
                ("1", "五言绝句"),
                ("2", "七言绝句")
//                ("3", "五言律诗"),
//                ("4", "七言律诗")
            ]
        )
        params["format"] = formatData.data.first!.key
        
        styleData = FlatSelectorData(
            key: "style",
            title: "位置",
            data: [
//                ("1", "婉约"),
//                ("2", "豪放"),
//                ("3", "田园")
                ("1", "藏头"),
                ("2", "藏尾")
            ]
        )
        params["style"] = styleData.data.first!.key
        
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        hideKeyboard()
    }
    
    func initView() {
        title = application.name
        initNavigationBar()
        view.backgroundColor = Theme.color.content
        shareButton = UIBarButtonItem(image: UIImage.ionicon(with: .iosOpenOutline, textColor: Theme.textColor.b2, size: CGSize(width: 24, height: 24)), style: .plain, target: self, action: #selector(handleShare))
        shareButton.tintColor = Theme.textColor.b2
        navigationBar.topItem?.rightBarButtonItem = shareButton
        
        scrollView = TouchThroughScrollView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerX.equalTo(scrollView)
            make.height.equalTo(scrollView.frame.height + 1)
        }
        
        let width = view.frame.width - 32
        
        poetryView = UIView(frame: CGRect(x: 0, y: 0, width: width, height: poetryMinHeight))
        contentView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(poetryView.frame.height)
        }
        initPoetryView()
        
        editorView = UIView()
        editorView.backgroundColor = Theme.color.content
        contentView.addSubview(editorView)
        editorView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().offset(poetryView.frame.height)
            make.height.equalTo(100)
        }
        
        changeButton = UIButton()
        poetryView.addSubview(changeButton)
        changeButton.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
        }
        changeButton.setTitleColor(Theme.color.tint, for: .normal)
        changeButton.titleLabel?.font = UIFont.ionicon(of: 14)
        changeButton.setTitle(String.ionicon(with: .iosRefresh) + " 换一换", for: .normal)
        changeButton.addTarget(self, action: #selector(self.handleChangePoetry), for: .touchUpInside)
        changeButton.isHidden = true
        
        poetryView.bringSubviewToFront(poetryErrorView)
        
        keywordField = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 32))
        keywordField.layer.addBorder(Theme.color.selected, thickness: 1, edge: .bottom)
        keywordField.placeholder = "填写藏头的句子，最多八个字哦～"
        keywordField.font = Theme.font.text.withSize(16)
        editorView.addSubview(keywordField)
        keywordField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(24)
            make.height.equalTo(keywordField.frame.height)
        }
        keywordField.delegate = self
        
        formatSelector = FlatSelector(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        formatSelector.cols = 4
        formatSelector.dataSource = formatData
        formatSelector.didChange = handleChange
        if let selectedKey = params[formatData.key] {
            formatSelector.selectedKey = selectedKey
        }
        
        editorView.addSubview(formatSelector)
        formatSelector.snp.makeConstraints({ (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(formatSelector.frame.height)
            make.top.equalTo(keywordField.snp.bottom).offset(24)
        })
        
        styleSelector = FlatSelector(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        styleSelector.cols = 4
        styleSelector.dataSource = styleData
        styleSelector.didChange = handleChange
        if let selectedKey = params[styleData.key] {
            styleSelector.selectedKey = selectedKey
        }
        
        editorView.addSubview(styleSelector)
        styleSelector.snp.makeConstraints({ (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(styleSelector.frame.height)
            make.top.equalTo(formatSelector.snp.bottom).offset(24)
        })
        
        doneButton = UIButton(frame: CGRect(x: 0, y: 0, width: width, height: 40))
        editorView.addSubview(doneButton)
        doneButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(styleSelector.snp.bottom).offset(24)
            make.height.equalTo(doneButton.frame.height)
        }
        doneButton.setTitle("生成一下", for: .normal)
        doneButton.setTitleColor(Theme.textColor.w1, for: .normal)
        doneButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        doneButton.backgroundColor = Theme.color.tint
        doneButton.addTarget(self, action: #selector(self.handleDone), for: .touchUpInside)
        doneButton.setCornerRadius(4)
        
        setContentHeight()
    }
    
    func initPoetryView() {
        poetryTextView = UITextView()
        poetryTextView.backgroundColor = .clear
        poetryTextView.setFont(Theme.font.text.withSize(16))
        poetryTextView.setTextColor(Theme.textColor.b1)
        poetryTextView.isEditable = false
        poetryTextView.isScrollEnabled = false
        
        poetryView.addSubview(poetryTextView)
        poetryTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(32)
            make.height.equalTo(0)
        }
        
        poetryErrorView = UIView()
        poetryView.addSubview(poetryErrorView)
        poetryErrorView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        poetryErrorView.backgroundColor = Theme.color.contentBackgroundAlpha
        poetryErrorView.isHidden = true
        
        let errorLabel = UILabel()
        poetryErrorView.addSubview(errorLabel)
        errorLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        errorLabel.setFont(Theme.font.text.withSize(14))
        errorLabel.setTextColor(Theme.textColor.b2)
        errorLabel.text = "写不出来了，换个句子试试～"
    }
    
    func renderView() {
        if poetryIndex >= poetrys.count {
            return
        }
        
        let poetry = poetrys[poetryIndex]
        let width = view.frame.width - 32
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 8
        style.lineSpacing = 4
        style.alignment = .center
        
        poetryTextView.attributedText = NSAttributedString(string: poetry.joined(separator: "\n"), attributes: [
            NSAttributedString.Key.paragraphStyle: style,
            NSAttributedString.Key.font: poetryTextView.font!,
            NSAttributedString.Key.foregroundColor: poetryTextView.textColor!
            ])
        
        var poetryTextViewHeight: CGFloat = 24
        let size = poetryTextView.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        poetryTextViewHeight = size.height
        
        poetryTextView.frame = CGRect(x: 0, y: 32, width: poetryTextView.frame.width, height: poetryTextViewHeight)
        poetryTextView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryTextView.frame.height)
        }
        
        let poetryViewHeight = max(poetryMinHeight, poetryTextViewHeight + 32 + 16)
        poetryView.frame = CGRect(x: 16, y: 0, width: poetryView.frame.width, height: poetryViewHeight)
        poetryView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryView.frame.height)
        }
        
        UIView.animate(withDuration: 0.4, animations: {
            self.view.layoutIfNeeded()
        })
        
        setContentHeight()
    }
    
    @objc
    func handleShare() {
        if AuthServive.user == nil {
            LoginViewController.present()
            return
        }
        if poetryIndex < poetrys.count {
            let content = WikiPoetryContent(
                id: "",
                title: "",
                author: "",
                dynasty: "",
                genre: .诗,
                description: "",
                paragraghs: poetrys[poetryIndex],
                translate: [],
                annotate: [],
                appreciation: [],
                background: [],
                tags: []
            )
            let poetry = WikiPoetry(
                author: WikiAuthorGroupItem(
                    name: "",
                    sentence: "",
                    description: "",
                    dynasty: "",
                    count: 0
                ),
                content: content,
                action: WikiPoetryAction(
                    uid: 0,
                    pid: "",
                    like: false
                ),
                info: WikiPoetryInfo(
                    likes: [],
                    comments: []
                ),
                readHistoryId: nil
            )
            
            let controller = SharePoetryViewController()
            controller.modalPresentationStyle = .overFullScreen
            controller.poetry = poetry
            controller.isHead = true
            present(controller, animated: true, completion: nil)
            
        } else {
            toast(message: "没有可分享的诗", type: .warn)
        }
    }
    
    func setContentHeight() {
        var height: CGFloat = 0
        var editorHeight: CGFloat = 0
        
        editorHeight += keywordField.frame.height + 24
        editorHeight += formatSelector.frame.height + 24
        editorHeight += styleSelector.frame.height + 24
        editorHeight += doneButton.frame.height + 24
        editorHeight += 24
        
        height += poetryView.frame.height + editorHeight
        
        editorView.snp.updateConstraints { (make) in
            make.height.equalTo(editorHeight)
        }
        
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(max(scrollView.frame.height + 1, height))
        }
        
        if !poetrys.isEmpty {
            updateEditorViewTop(height: poetryView.frame.height)
        }
    }
    
    func loadData() {
        var keyword = "我爱诗词"
        if let k = keywordField.text, !k.isEmpty {
            keyword = k
        }
        
        params["start"] = keyword
        poetryErrorView.isHidden = true
        view.showLoadingView(cover: scrollView)
        DiscoverService.loadHeadPoetry(params: params).map{ result -> Void in
            if result.isEmpty {
                self.poetryErrorView.isHidden = false
            } else {
                self.poetrys = result
                self.poetryIndex = 0
                self.changeButton.isHidden = result.count <= 1
                self.renderView()
            }
            }.catch{ error in
                self.toast(error: error)
            }.finally {
            self.view.hideLoadingView()
        }
    }
    
    func hideKeyboard() {
        if keywordField.isFirstResponder {
            keywordField.resignFirstResponder()
//            updateEditorViewTop(height: poetryView.frame.height)
        }
    }
    
    func updateEditorViewTop(height: CGFloat) {
        editorView.snp.updateConstraints({ (make) in
            make.top.equalToSuperview().offset(height)
        })
        UIView.animate(withDuration: 0.3, animations: {
            self.view.layoutIfNeeded()
        })
    }
    
    func handleChange(_ key: String, _ value: String) {
        params[key] = value
    }
    
    @objc func handleChangePoetry() {
        if poetryIndex < poetrys.count - 1 {
            poetryIndex += 1
        } else {
            poetryIndex = 0
        }
        renderView()
    }
    
    @objc func handleDone() {
        hideKeyboard()
        loadData()
    }
}

extension DiscoverHeadPoetryViewController: UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if let text = textField.text, text.count > keywordMaxLength {
            textField.text = String(text[..<text.index(text.startIndex, offsetBy: keywordMaxLength)])
        }
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        changeButton.isHidden = true
        updateEditorViewTop(height: 24)
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        changeButton.isHidden = poetrys.count <= 1
        updateEditorViewTop(height: poetryView.frame.height)
        return true
    }
}







