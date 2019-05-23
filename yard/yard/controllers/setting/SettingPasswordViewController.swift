//
//  SettingPasswordViewController.swift
//  yard
//
//  Created by wen on 2019/2/7.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class SettingPasswordViewController: BaseViewController {

    var oldTextField: UITextField!
    var passwordTextField: UITextField!
    var againTextField: UITextField!
    var doneButton: UIButton!
    var parentController: UIViewController!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        resignTextFieldsFirstResponder()
    }
    
    func resignTextFieldsFirstResponder() {
        if oldTextField.isFirstResponder {
            oldTextField.resignFirstResponder()
        }
        if passwordTextField.isFirstResponder {
            passwordTextField.resignFirstResponder()
        }
        if againTextField.isFirstResponder {
            againTextField.resignFirstResponder()
        }
    }
    
    func initView() {
        title = "修改密码"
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
        
        let textWrapView2 = UIView()
        view.addSubview(textWrapView2)
        textWrapView2.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(textWrapView.snp.bottom).offset(12)
            make.height.equalTo(44 * 2)
        }
        textWrapView2.backgroundColor = Theme.color.white
        
        oldTextField = UITextField()
        view.addSubview(oldTextField)
        oldTextField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        oldTextField.placeholder = "旧密码"
        style(textField: oldTextField)
        
        passwordTextField = UITextField()
        view.addSubview(passwordTextField)
        passwordTextField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalTo(oldTextField.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        passwordTextField.placeholder = "新密码(长度6位及以上)"
        style(textField: passwordTextField)
        
        againTextField = UITextField()
        view.addSubview(againTextField)
        againTextField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalTo(passwordTextField.snp.bottom)
            make.height.equalTo(44)
        }
        againTextField.placeholder = "再次输入新密码"
        style(textField: againTextField)
        
        doneButton = UIButton()
        view.addSubview(doneButton)
        doneButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(againTextField.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        doneButton.backgroundColor = Theme.color.white
        doneButton.titleLabel?.font = Theme.font.text.withSize(14)
        doneButton.setTitleColor(Theme.textColor.tint, for: .normal)
        doneButton.setTitle("保存密码", for: .normal)
        doneButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }

    func style(textField: UITextField) {
        textField.font = Theme.font.text.withSize(14)
        textField.textColor = Theme.textColor.black
        textField.isSecureTextEntry = true
    }
    
    @objc
    func handleSave() {
        if !verify() {
            return
        }
        guard let user = AuthServive.user else {
            return
        }
        
        view.showLoadingView()
        let v = (passwordTextField.text ?? "").md5()
        let o = (oldTextField.text ?? "").md5()
        MineService.saveUserInfo(id: user.id, key: "password", value: v, old: o).map{ _ -> Void in
            self.toast(message: "保存成功", type: .success)
            Utils.setTimeout(1, block: {
                self.navigationController?.popToViewController(self.parentController, animated: true)
            })
            }.catch{ error in
                self.toast(error: error)
            }.finally {
                self.view.hideLoadingView()
        }
    }
    
    func verify() -> Bool {
        guard let o = oldTextField.text, !o.isEmpty else {
            toast(message: "请输入旧密码", type: .error)
            return false
        }
        
        guard let p = passwordTextField.text, !p.isEmpty else {
            toast(message: "请输入新密码", type: .error)
            return false
        }
        
        if p.count < 6 {
            toast(message: "新密码长度不足", type: .error)
            return false
        }
        
        guard let a = againTextField.text, !a.isEmpty else {
            toast(message: "请再次输入新密码", type: .error)
            return false
        }
        
        if p != a {
            toast(message: "两次密码输入不一致", type: .error)
            return false
        }
        
        return true
    }
}
