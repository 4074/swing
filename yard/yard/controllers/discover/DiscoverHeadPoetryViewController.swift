//
//  DiscoverHeadPoetryViewController.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverHeadPoetryViewController: UIViewController {

    var application: DiscoverApplication!
    var navigationBar: UINavigationBar!
    var scrollView: UIScrollView!
    var contentView: UIView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var poetryView: UIView!
    var poetryTextView: UITextView!
    
    var keywordField: UITextField!
    var formatSelector: FlatSelector!
    var styleSelector: FlatSelector!
    
    var doneButton: UIButton!
    
    var formatData: FlatSelectorData!
    var styleData: FlatSelectorData!
    var params = [String: String]()
    
    var poetry = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        formatData = FlatSelectorData(
            key: "format",
            title: "格式",
            data: [
                ("1", "五言绝句"),
                ("2", "七言绝句"),
                ("3", "五言律诗"),
                ("4", "七言律诗")
            ]
        )
        params["format"] = formatData.data.first!.key
        
        styleData = FlatSelectorData(
            key: "style",
            title: "风格",
            data: [
                ("1", "婉约"),
                ("2", "豪放"),
                ("3", "田园")
            ]
        )
        params["style"] = styleData.data.first!.key
        
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        keywordField.resignFirstResponder()
    }
    
    func initView() {
        view.backgroundColor = Theme.color.white
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: application.name)
        _ = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        
        scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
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
        
        poetryView = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 151))
        contentView.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.height.equalTo(poetryView.frame.height)
        }
        initPoetryView()
        
        keywordField = UITextField(frame: CGRect(x: 0, y: 0, width: width, height: 32))
        keywordField.layer.addBorder(Theme.color.grayBorder, thickness: 1, edge: .bottom)
        keywordField.placeholder = "填写藏头的句子啦～"
        keywordField.font = Theme.font.text.withSize(14)
        contentView.addSubview(keywordField)
        keywordField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(poetryView.snp.bottom).offset(24)
            make.height.equalTo(keywordField.frame.height)
        }
        
        formatSelector = FlatSelector(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        formatSelector.dataSource = formatData
        formatSelector.didChange = handleChange
        if let selectedKey = params[formatData.key] {
            formatSelector.selectedKey = selectedKey
        }
        
        contentView.addSubview(formatSelector)
        formatSelector.snp.makeConstraints({ (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.height.equalTo(formatSelector.frame.height)
            make.top.equalTo(keywordField.snp.bottom).offset(24)
        })
        
        styleSelector = FlatSelector(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        styleSelector.dataSource = styleData
        styleSelector.didChange = handleChange
        if let selectedKey = params[styleData.key] {
            styleSelector.selectedKey = selectedKey
        }
        
        contentView.addSubview(styleSelector)
        styleSelector.snp.makeConstraints({ (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.height.equalTo(styleSelector.frame.height)
            make.top.equalTo(formatSelector.snp.bottom).offset(24)
        })
        
        doneButton = UIButton(frame: CGRect(x: 0, y: 0, width: width, height: 40))
        contentView.addSubview(doneButton)
        doneButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(styleSelector.snp.bottom).offset(24)
            make.height.equalTo(doneButton.frame.height)
        }
        doneButton.setTitle("生成一下", for: .normal)
        doneButton.setTitleColor(UIColor.white, for: .normal)
        doneButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        doneButton.backgroundColor = Theme.color.red
        doneButton.addTarget(self, action: #selector(self.handleDone), for: .touchUpInside)
        doneButton.setCornerRadius(4)
        
        spinView = Shaper.createSpinView(view: scrollView)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
        
        setContentHeight()
    }
    
    func initPoetryView() {
        poetryTextView = UITextView()
        poetryTextView.setFont(Theme.font.text.withSize(14))
        poetryTextView.setTextColor(Theme.textColor.black)
        poetryTextView.isEditable = false
        
        poetryView.addSubview(poetryTextView)
        poetryTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(16)
            make.width.equalTo(DeviceInfo.resolution.width)
            make.height.equalTo(0)
        }
    }
    
    func renderView() {
        let width = view.frame.width - 32
        let style = NSMutableParagraphStyle()
        style.paragraphSpacing = 8
        style.lineSpacing = 4
        style.alignment = .center
        
        poetryTextView.attributedText = NSAttributedString(string: poetry.joined(separator: "\n"), attributes: [
            NSAttributedStringKey.paragraphStyle: style,
            NSAttributedStringKey.font: poetryTextView.font!,
            NSAttributedStringKey.foregroundColor: poetryTextView.textColor!
            ])
        
        var poetryTextViewHeight: CGFloat = 24
        let size = poetryTextView.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
        poetryTextViewHeight = size.height
        
        poetryTextView.frame = CGRect(x: 0, y: 0, width: width, height: poetryTextViewHeight)
        poetryTextView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryTextView.frame.height)
        }
        
        poetryView.frame = CGRect(x: 0, y: 0, width: width, height: poetryTextViewHeight + 32)
        poetryView.snp.updateConstraints { (make) in
            make.height.equalTo(poetryView.frame.height)
        }
        
        UIView.animate(withDuration: 0.4, animations: {
            self.view.layoutIfNeeded()
        })
        
        setContentHeight()
    }
    
    func setContentHeight() {
        var height: CGFloat = 0
        
        height += poetryView.frame.height
        height += keywordField.frame.height + 24
        height += formatSelector.frame.height + 24
        height += styleSelector.frame.height + 24
        height += doneButton.frame.height + 24
        height += 24
        
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(max(scrollView.frame.height + 1, height))
        }
    }
    
    func loadData() {
        var keyword = "诗词大师"
        if let k = keywordField.text, !k.isEmpty {
            keyword = k
        }
        
        params["start"] = keyword
        scrollView.toggleSpinView(spinView, visible: true)
        DiscoverService.loadHeadPoetry(params: params).then{ result -> Void in
            self.poetry = result
            self.renderView()
            }.always {
                self.scrollView.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func handleChange(_ key: String, _ value: String) {
        params[key] = value
    }
    
    @objc func handleDone() {
        loadData()
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }
}
