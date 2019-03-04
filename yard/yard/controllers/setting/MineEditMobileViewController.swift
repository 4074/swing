//
//  MineEditMobileViewController.swift
//  yard
//
//  Created by wen on 2019/3/3.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit
import Regex

class MineEditMobileViewController: TextEditViewController {

    var user: User!
    var codeTextWrapView: UIView!
    var codeTextField: UITextField!
    var codeButton: UIButton!
    var timer: Timer?
    
    override func viewDidLoad() {
        placeholder = "输入手机号码"
        
        super.viewDidLoad()
    }
    
    override func initView() {
        super.initView()
        
        textField.keyboardType = .phonePad
        
        codeTextWrapView = UIView()
        view.addSubview(codeTextWrapView)
        codeTextWrapView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(textWrapView.snp.bottom)
            make.height.equalTo(44)
        }
        codeTextWrapView.backgroundColor = Theme.color.white
        
        codeButton = UIButton()
        codeTextWrapView.addSubview(codeButton)
        codeButton.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(140)
        }
        codeButton.setTitle("获取验证码", for: .normal)
        codeButton.setTitleColor(Theme.textColor.black, for: .normal)
        codeButton.setTitleColor(Theme.textColor.gray, for: .disabled)
        codeButton.setTitleColor(Theme.textColor.gray, for: .highlighted)
        codeButton.contentHorizontalAlignment = .right
        codeButton.titleLabel?.font = Theme.font.text.withSize(14)
        codeButton.addTarget(self, action: #selector(handleCodeButton), for: .touchUpInside)
        
        codeTextField = UITextField()
        codeTextWrapView.addSubview(codeTextField)
        codeTextField.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalTo(codeButton.snp.leading)
            make.height.equalTo(24)
        }
        codeTextField.font = Theme.font.text.withSize(16)
        codeTextField.textColor = Theme.textColor.black
        codeTextField.placeholder = "输入验证码"
        codeTextField.keyboardType = .phonePad
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }
    
    func sendCode(mobile: String) {
        codeTextField.text = ""
        codeTextField.becomeFirstResponder()
        AuthServive.sendCode(mobile: mobile, type: "bind").then { _ -> Void in
            self.renderCodeButton()
            }.catch{ error in
                self.toast(error: error)
        }
    }
    
    @objc
    func handleCodeButton() {
        if let mobile = getMobile() {
            sendCode(mobile: mobile)
        } else {
            toast(message: "请输入正确的手机号码", type: .error)
        }
    }
    
    func getMobile() -> String? {
        var result: String?
        if let mobile = textField.text, !mobile.isEmpty {
            if Utils.isMobile(mobile) {
                result = mobile
            }
        }
        return result
    }
    
    func renderCodeButton() {
        var second = 60
        
        codeButton.setTitle("\(second)s后重新获取", for: .disabled)
        codeButton.isEnabled = false
        
        timer?.invalidate()
        timer = Utils.setInterval(1) {
            second -= 1
            if second == 0 {
                self.timer?.invalidate()
                self.codeButton.isEnabled = true
            } else {
                self.codeButton.setTitle("\(second)s后重新获取", for: .disabled)
            }
        }
    }
    
    @objc
    override func handleDoneButton() {
        if let mobile = textField.text, Utils.isMobile(mobile), let code = codeTextField.text, !code.isEmpty {
            
            view.showLoadingView()
            doneButton.isEnabled = false
            MineService.saveUserInfo(id: user.id, key: "mobile", value: mobile, old: code).then{ result -> Void in
                AuthServive.user = result
                _ = AuthServive.user?.save()
                self.navigationController?.popViewController(animated: true)
                }.catch{ error in
                    self.toast(error: error)
                    self.doneButton.isEnabled = true
                }.always{
                    self.view.hideLoadingView()
            }
            
        } else {
            toast(message: "请输入正确的手机号码和验证码", type: .error)
        }
    }
}
