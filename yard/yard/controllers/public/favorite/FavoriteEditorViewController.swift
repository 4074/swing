//
//  FavoriteEditorViewController.swift
//  yard
//
//  Created by wen on 2018/8/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import LCActionSheet

class FavoriteEditorViewController: BaseViewController {
    
    var doneButton: UIBarButtonItem!
    var tableView: TouchThroughTableView!
    var dataSource: FavoriteItem?
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var removeButton: UIButton!
    var actionSheet: LCActionSheet?
    var removeVisible: Bool = true
    
    var verified: Bool = false {
        didSet {
            doneButton.tintColor = verified ? Theme.textColor.green : Theme.textColor.lightGray
        }
    }
    var descriptionMaxCount: Int = 80
    
    var nameTextField: UITextField!
    var descriptionTextView: UITextView!
    var privacySwitch: UISwitch!
    var privacyTipsLabel: UILabel!
    var privacyTips: [Bool: String] = [
        true: "只有你可以查看这个诗单",
        false: "这个诗单未来被关注后，将无法设置为私密"
    ]
    
    var didSave: ((_ data: FavoriteItem, _ isRemove: Bool) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        resetFirstResponder()
    }
    
    func initView() {
        let title = (dataSource == nil ? "创建" : "编辑") + "诗单"
        
        if dataSource == nil, let user = AuthServive.getUserLite() {
            removeVisible = false
            dataSource = FavoriteItem(
                id: 0,
                author: user,
                pids: [],
                name: "",
                description: "",
                privacy: false,
                followers: []
            )
        }
        
        initNavigationBar(title: title, withBack: false)
        _ = Shaper.addCloseButton(navigationBar, action: #selector(close))
        doneButton = UIBarButtonItem(title: "完成", style: .plain, target: self, action: #selector(done))
        doneButton.tintColor = Theme.textColor.lightGray
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .normal)
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .selected)
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .focused)
        navigationBar.topItem?.rightBarButtonItem = doneButton
        
        tableView = TouchThroughTableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.backgroundColor = Theme.color.grayBackground
        
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 320))
        
        let editorView = UIView()
        tableHeaderView.addSubview(editorView)
        editorView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(128)
        }
        editorView.backgroundColor = Theme.color.white
        
        nameTextField = UITextField()
        editorView.addSubview(nameTextField)
        nameTextField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(24)
        }
        nameTextField.attributedPlaceholder = NSAttributedString(string: "诗单标题", attributes: [NSAttributedStringKey.foregroundColor: UIColor.lightGray])
        nameTextField.font = Theme.font.boldText.withSize(18)
        nameTextField.addTarget(self, action: #selector(handleNameChange), for: .editingChanged)
        
        let line = UIView()
        editorView.addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalTo(nameTextField.snp.bottom).offset(16)
            make.height.equalTo(0.4)
        }
        line.backgroundColor = Theme.color.darkBorder
        
        descriptionTextView = UITextView()
        editorView.addSubview(descriptionTextView)
        descriptionTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(line.snp.bottom).offset(16)
            make.bottom.equalToSuperview().inset(16)
        }
        descriptionTextView.font = Theme.font.text.withSize(16)
        descriptionTextView.addPlaceholder("一句话介绍诗单")
        descriptionTextView.textContainerInset = .zero
        descriptionTextView.contentInset = .zero
        descriptionTextView.textContainer.lineFragmentPadding = 0
        descriptionTextView.delegate = self
        
        let privacyView = UIView()
        tableHeaderView.addSubview(privacyView)
        privacyView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(editorView.snp.bottom).offset(16)
            make.height.equalTo(48)
        }
        privacyView.backgroundColor = Theme.color.white
        
        privacyTipsLabel = UILabel()
        tableHeaderView.addSubview(privacyTipsLabel)
        privacyTipsLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(privacyView.snp.bottom).offset(8)
        }
        privacyTipsLabel.font = Theme.font.text.withSize(12)
        privacyTipsLabel.textColor = Theme.textColor.gray
        privacyTipsLabel.text = privacyTips[false]
        
        let privacyLabel = UILabel()
        privacyView.addSubview(privacyLabel)
        privacyLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        privacyLabel.font = Theme.font.text.withSize(16)
        privacyLabel.textColor = Theme.textColor.black
        privacyLabel.text = "设为私密"
        
        privacySwitch = UISwitch()
        privacyView.addSubview(privacySwitch)
        privacySwitch.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        privacySwitch.addTarget(self, action: #selector(handleSwitch), for: .valueChanged)
        
        if removeVisible {
            removeButton = UIButton()
            tableHeaderView.addSubview(removeButton)
            removeButton.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.top.equalTo(privacyView.snp.bottom).offset(40)
                make.height.equalTo(48)
            }
            removeButton.setTitle("删除诗单", for: .normal)
            removeButton.setTitleColor(Theme.textColor.red, for: .normal)
            removeButton.backgroundColor = Theme.color.white
            removeButton.titleLabel?.font = Theme.font.text.withSize(16)
            removeButton.addTarget(self, action: #selector(handleRemove), for: .touchUpInside)
        }
        
        tableView.tableHeaderView = tableHeaderView
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(tableView)
        }
        
        if let item = dataSource {
            verified = !item.name.isEmpty
            privacySwitch.isEnabled = item.followers.isEmpty
        }
        
        renderView()
    }
    
    func renderView() {
        if let item = dataSource {
            nameTextField.text = item.name
            descriptionTextView.text = item.description
            privacySwitch.isOn = item.privacy
            privacyTipsLabel.text = privacyTips[item.privacy]
        }
    }
    
    func resetFirstResponder() {
        if nameTextField.isFirstResponder {
            nameTextField.resignFirstResponder()
        } else if descriptionTextView.isFirstResponder {
            descriptionTextView.resignFirstResponder()
        }
    }
    
    @objc
    func handleSwitch() {
        dataSource?.privacy = privacySwitch.isOn
        renderView()
    }
    
    @objc
    func handleNameChange() {
        let text = nameTextField.text ?? ""
        dataSource?.name = text
        verified = !text.isEmpty
    }
    
    @objc
    func handleRemove() {
        if actionSheet == nil {
            actionSheet = Shaper.createActionSheet(title: "确定要删除此诗单吗？", buttons: ["删除"], didSelected: {index in
                
                if index == 1 {
                    self.remove()
                }
                
            }, color: Theme.color.red)
        }
        
        actionSheet!.show()
    }
    
    func remove() {
        guard let item = dataSource else {
            return
        }
        view.toggleSpinView(spinView, visible: true)
        MineService.removePoetryFavorite(source: item).then{ _ -> Void in
            if let d = self.didSave {
                d(item, true)
            }
            self.close()
        }.always {
            self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    @objc
    func done() {
        guard let item = dataSource else {
            return
        }
        view.toggleSpinView(spinView, visible: true)
        MineService.savePoetryFavorite(source: item).then{ result -> Void in
            self.dataSource = result
            if let d = self.didSave {
                d(result, false)
            }
            self.close()
        }.always {
            self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    @objc
    func close() {
        if nameTextField.isFirstResponder {
            nameTextField.resignFirstResponder()
        } else if descriptionTextView.isFirstResponder {
            descriptionTextView.resignFirstResponder()
        }
        self.dismiss(animated: true, completion: nil)
    }
}

extension FavoriteEditorViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        var text = textView.text ?? ""
        if text.count > descriptionMaxCount {
            text = String(text.prefix(descriptionMaxCount))
            textView.text = text
        }
        dataSource?.description = text
    }
}
