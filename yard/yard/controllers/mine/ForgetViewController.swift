//
//  ForgetViewController.swift
//  yard
//
//  Created by wen on 2019/2/9.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class ForgetViewController: BaseViewController {

    var textField: UITextField!
    var doneButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if textField.isFirstResponder {
            textField.resignFirstResponder()
        }
    }
    
    func initView() {
        title = "忘记密码"
        initNavigationBar()
        view.backgroundColor = Theme.color.background
        
        let textWrapView = UIView()
        view.addSubview(textWrapView)
        textWrapView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        textWrapView.backgroundColor = Theme.color.white
        
        textField = UITextField()
        view.addSubview(textField)
        textField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        textField.placeholder = "输入邮箱"
        textField.font = Theme.font.text.withSize(14)
        textField.textColor = Theme.textColor.black
        textField.keyboardType = .emailAddress
        
        doneButton = UIButton()
        view.addSubview(doneButton)
        doneButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(textField.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        doneButton.backgroundColor = Theme.color.white
        doneButton.titleLabel?.font = Theme.font.text.withSize(14)
        doneButton.setTitleColor(Theme.textColor.tint, for: .normal)
        doneButton.setTitle("发送重置密码邮件", for: .normal)
        doneButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.bottom.equalToSuperview()
        }
    }
    
    @objc
    func handleSave() {
        if let email = textField.text, email.contains("@") {
            view.showLoadingView()
            AuthServive.forget(email: email).then{ _ -> Void in
                self.toast(message: "发送成功，请查收邮件", type: .success)
                Utils.setTimeout(1, block: {
                    self.goBack()
                })
                }.catch{ error in
                    self.toast(error: error)
                }.always {
                    self.view.hideLoadingView()
            }
        } else {
            toast(message: "请输入正确的邮箱", type: .error)
        }
    }
}
