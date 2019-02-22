//
//  LoginMobileViewController.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit
import OpenShare
import Regex

class LoginMobileViewController: BaseViewController, UIGestureRecognizerDelegate {
    
    var titleLabel: UILabel!
    var tipsTextView: UITextView!
    var loginBox: UIView!
    var usernameTextField: UITextField!
    var passwordTextField: UITextField!
    var loginButton: UIButton!
    
    var mobileView: MobileView!
    var codeView: VerifyCodeView!
    
    var goRegisterButton: UIButton!
    var forgetButton: UIButton!
    var goLoginButton: UIButton!
    
    var didDisappear: ((Bool) -> Void)?
    
    var isChangeFocus: Bool = false
    var loginBoxFrame: (normal: CGRect, focus: CGRect) = (.zero, .zero)
    
    var mode = "login"
    var didRegister: ((User) -> Void)?
    var didBack: (() -> Void)?
    
    static func present(parent: UIViewController? = nil, controller: LoginMobileViewController? = nil) {
        var parent = parent
        if parent == nil {
            if var topController = UIApplication.shared.keyWindow?.rootViewController {
                while let presentedViewController = topController.presentedViewController {
                    topController = presentedViewController
                }
                parent = topController
            }
        }
        let c = controller ?? LoginMobileViewController()
        let na = UINavigationController(rootViewController: c)
        na.isNavigationBarHidden = true
        na.modalTransitionStyle = .coverVertical
        
        parent?.present(na, animated: true, completion: nil)
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        initView()
        
//        OpenShare.qqAuth("诗芸", success: { (result) in
//            print("success")
//        }) { (result, error) in
//            print("fail")
//        }
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        resignTextFieldsFirstResponder()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        resignTextFieldsFirstResponder()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if let _ = AuthServive.user {
            SocketService.emitBadge()
            didDisappear?(true)
        } else {
            didDisappear?(false)
        }
    }
    
    func initView() {
        initNavigationBar()
        view.backgroundColor = Theme.color.white
        Shaper.setNavigationBarClear(navigationBar)
        
        let backButton = Shaper.addCloseButton(navigationBar)
        backButton.action = #selector(self.goBack)
        
        initLoginBox()
        renderForMode()
    }
    
    func initLoginBox() {
        let boxWidth = min(300, DeviceInfo.resolution.width - 64)
        loginBox = UIView()
        view.addSubview(loginBox)
        loginBox.snp.makeConstraints { (make) in
            make.top.equalTo(navigationBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalTo(boxWidth)
            make.bottom.equalToSuperview()
        }
        
        titleLabel = UILabel()
        loginBox.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(8)
        }
        titleLabel.font = Theme.font.bold.withSize(20)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.text = "登录诗芸"
        
        tipsTextView = UITextView()
        view.addSubview(tipsTextView)
        tipsTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(18)
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
        }
        tipsTextView.textContainerInset = .zero
        tipsTextView.isEditable = false
        tipsTextView.isScrollEnabled = false
        tipsTextView.clipsToBounds = true
        tipsTextView.textAlignment = .center
        tipsTextView.linkTextAttributes = [
            NSAttributedStringKey.foregroundColor.rawValue: Theme.textColor.link
        ]
        tipsTextView.delegate = self
        
        let tipsStyle = NSMutableParagraphStyle()
        tipsStyle.alignment = .center
        
        let tips = NSMutableAttributedString(string: "注册即代表同意 诗芸使用协议、隐私政策", attributes: [
            NSAttributedStringKey.foregroundColor: Theme.textColor.gray,
            NSAttributedStringKey.font: Theme.font.text.withSize(14),
            NSAttributedStringKey.paragraphStyle: tipsStyle
            ])
        tips.addAttribute(NSAttributedStringKey.link, value: "agreement:login", range: NSRange(location: 8, length: 7))
        tips.addAttribute(NSAttributedStringKey.link, value: "privacy:login", range: NSRange(location: 15, length: 4))
        tipsTextView.attributedText = tips
        
        usernameTextField = UITextField(frame: CGRect(origin: CGPoint.zero, size: CGSize(width: DeviceInfo.resolution.width, height: 36)))
        loginBox.addSubview(usernameTextField)
        usernameTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(4)
            make.trailing.equalToSuperview().inset(4)
            make.top.equalTo(titleLabel.snp.bottom).offset(60)
            make.height.equalTo(48)
        }
        usernameTextField.keyboardType = .asciiCapable
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no
        usernameTextField.placeholder = "邮箱"
        usernameTextField.delegate = self
        usernameTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        usernameTextField.returnKeyType = .next
        styleTextField(usernameTextField)
        
        passwordTextField = UITextField(frame: usernameTextField.frame)
        loginBox.addSubview(passwordTextField)
        passwordTextField.snp.makeConstraints { make in
            make.leading.equalTo(usernameTextField)
            make.trailing.equalTo(usernameTextField)
            make.top.equalTo(usernameTextField.snp.bottom).offset(16)
            make.height.equalTo(48)
        }
        passwordTextField.isSecureTextEntry = true
        passwordTextField.placeholder = "密码"
        passwordTextField.delegate = self
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        passwordTextField.returnKeyType = .done
        styleTextField(passwordTextField)
        
        loginButton = UIButton()
        loginBox.addSubview(loginButton)
        loginButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(passwordTextField.snp.bottom).offset(32)
            make.height.equalTo(48)
        }
        loginButton.setCornerRadius(4)
        loginButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.2)
        loginButton.isEnabled = false
        loginButton.setTitle("登录", for: .normal)
        loginButton.setFont(16)
        loginButton.setTextColor(Theme.textColor.whiteButton)
        loginButton.addTarget(self, action: #selector(self.handleLoginButton), for: .touchUpInside)
        
        goRegisterButton = UIButton()
        loginBox.addSubview(goRegisterButton)
        goRegisterButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalTo(loginButton.snp.bottom).offset(16)
            make.width.equalTo(96)
            make.height.equalTo(32)
        }
        goRegisterButton.titleLabel?.font = Theme.font.text.withSize(15)
        goRegisterButton.setTextColor(Theme.textColor.tint)
        goRegisterButton.setTitle("帐号密码登录", for: .normal)
        goRegisterButton.addTarget(self, action: #selector(handleGoRegisterButton), for: .touchUpInside)
        
        forgetButton = UIButton()
        loginBox.addSubview(forgetButton)
        forgetButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.top.equalTo(loginButton.snp.bottom).offset(16)
            make.width.equalTo(64)
            make.height.equalTo(32)
        }
        forgetButton.titleLabel?.font = Theme.font.text.withSize(15)
        forgetButton.setTextColor(Theme.textColor.gray)
        forgetButton.setTitle("忘记密码", for: .normal)
        forgetButton.addTarget(self, action: #selector(handleForgetButton), for: .touchUpInside)
        
        goLoginButton = UIButton()
        loginBox.addSubview(goLoginButton)
        goLoginButton.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalTo(loginButton.snp.bottom).offset(16)
            make.width.equalTo(96)
            make.height.equalTo(32)
        }
        goLoginButton.titleLabel?.font = Theme.font.text.withSize(15)
        goLoginButton.setTextColor(Theme.textColor.tint)
        goLoginButton.setTitle("验证码登录", for: .normal)
        goLoginButton.addTarget(self, action: #selector(handleGoLoginButton), for: .touchUpInside)
        
        mobileView = MobileView()
        loginBox.addSubview(mobileView)
        mobileView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(60)
            make.height.equalTo(48)
        }
        
        codeView = VerifyCodeView()
        loginBox.addSubview(codeView)
        codeView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(mobileView.snp.bottom).offset(16)
            make.height.equalTo(48)
        }
        codeView.button.addTarget(self, action: #selector(handleCodeButton), for: .touchUpInside)
    }
    
    func renderForMode() {
        if mode == "login" {
            titleLabel.text = "验证码登录"
            goLoginButton.isHidden = true
            
            usernameTextField.isHidden = true
            passwordTextField.isHidden = true
            
        } else if mode == "register" {
            titleLabel.text = "帐号密码登录"
            goRegisterButton.isHidden = true
            tipsTextView.isHidden = true
            
            mobileView.isHidden = true
            codeView.isHidden = true
        }
    }
    
    func styleTextField(_ textField: UITextField) {
        textField.layer.addBorder(Theme.color.lightGrayBorder, edge: .bottom)
        textField.clipsToBounds = true
        textField.setFont(14)
        textField.setTextColor(Theme.textColor.black)
    }
    
    @objc override func goBack() {
        if let d = didBack {
            d()
        } else {
            dismiss(animated: true, completion: nil)
        }
    }
    
    func resignTextFieldsFirstResponder() {
        if usernameTextField.isFirstResponder {
            usernameTextField.resignFirstResponder()
        }
        if passwordTextField.isFirstResponder {
            passwordTextField.resignFirstResponder()
        }
        
        if mobileView.textField.isFirstResponder {
            mobileView.textField.resignFirstResponder()
        }
        if codeView.textField.isFirstResponder {
            codeView.textField.resignFirstResponder()
        }
    }
    
    @objc func handleLoginButton() {
        if verifyTextField() {
            if mode == "login" {
                login(username: usernameTextField.text!, password: passwordTextField.text!)
            } else if mode == "register" {
                login(username: usernameTextField.text!, password: passwordTextField.text!)
            }
            
            return
        }
    }
    
    @objc
    func handleForgetButton() {
        let controller = ForgetViewController()
        navigationController?.pushViewController(controller, animated: true)
    }
    
    func verifyTextField() -> Bool {
        var verified = false
        if mode == "login" {
            if let mobile = mobileView.textField.text, let code = codeView.textField.text, !mobile.isEmpty, !code.isEmpty {
                verified = true
            }
        } else {
            if let username = usernameTextField.text, let password = passwordTextField.text {
                if username.contains("@") && password.count >= 6 {
                    verified = true
                }
            }
        }
        
        
        return verified
    }
    
    func getMobile() -> String? {
        var result: String?
        if let mobile = mobileView.textField.text, !mobile.isEmpty {
            if Regex("^\\d{11}$").matches(mobile) {
                result = mobile
            }
        }
        return result
    }
    
    @objc
    func handleGoRegisterButton() {
        let controller = LoginMobileViewController()
        controller.mode = "register"
        controller.didRegister = { u in
            self.usernameTextField.text = u.email
        }
        controller.didBack = {
            controller.presentingViewController?.presentingViewController?.dismiss(animated: true, completion: nil)
        }
        let na = UINavigationController(rootViewController: controller)
        na.isNavigationBarHidden = true
        na.modalTransitionStyle = .flipHorizontal
        present(na, animated: true, completion: nil)
    }
    
    @objc
    func handleGoLoginButton() {
        self.goParentController()
    }
    
    @objc
    func handleCodeButton() {
        if let mobile = getMobile() {
            sendCode(mobile: mobile)
        } else {
            toast(message: "请输入正确的手机号码", type: .error)
        }
    }
    
    func goParentController() {
        self.dismiss(animated: true, completion: nil)
    }
    
    func login(username: String, password: String) {
        view.showLoadingView()
        _ = AuthServive.login(username: username, password: password).then { user -> Void in
            AuthServive.user = user
            _ = user.save()
            NotificationCenter.default.post(name: NotificationName.auth.loginSuccess, object: nil)
            self.goBack()
            }.catch(execute: { (error) in
                self.toast(message: error.localizedDescription, type: .error)
            }).always {
                self.view.hideLoadingView()
        }
    }
    
    func sendCode(mobile: String) {
        AuthServive.sendCode(mobile: mobile).then { _ -> Void in
            }.catch{ error in
                self.toast(error: error)
        }
    }
    
    func register(username: String, password: String) {
        view.showLoadingView()
        _ = AuthServive.register(username: username, password: password).then { user -> Void in
            self.toast(message: "注册成功，请直接登录", type: .success)
            self.didRegister?(user)
            Utils.setTimeout(1, block: {
                self.goParentController()
            })
            }.catch(execute: { (error) in
                self.toast(message: error.localizedDescription, type: .error)
            }).always {
                self.view.hideLoadingView()
        }
    }
    
    @objc
    func textFieldDidChange(_ textField: UITextField) {
        let verified = verifyTextField()
        if verified {
            loginButton.isEnabled = true
            loginButton.backgroundColor = Theme.color.tint
        } else {
            loginButton.isEnabled = false
            loginButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.2)
        }
        
    }
}

extension LoginMobileViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            isChangeFocus = true
            passwordTextField.becomeFirstResponder()
            _ = Utils.setTimeout(0.4, block: {
                self.isChangeFocus = false
            })
        } else if textField == passwordTextField {
            if verifyTextField() {
                handleLoginButton()
            } else {
                if usernameTextField.text == nil || usernameTextField.text!.isEmpty {
                    isChangeFocus = true
                    usernameTextField.becomeFirstResponder()
                    _ = Utils.setTimeout(0.4, block: {
                        self.isChangeFocus = false
                    })
                }
            }
        }
        
        return true
    }
}

extension LoginMobileViewController: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        switch URL.scheme {
        case "agreement":
            openPage(type: "agreement")
        case "privacy":
            openPage(type: "privacy")
        default:
            break
        }
        
        return true
    }
    
    func openPage(type: String) {
        //        Utils.setTimeout(0) {
        let controller = WebViewController()
        controller.url = Config.host + "page/" + type
        self.navigationController?.pushViewController(controller, animated: true)
        //        }
    }
}

class MobileView: UIView {
    
    var label: UILabel!
    var textField: UITextField!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        let line = UIView()
        line.backgroundColor = Theme.color.lightGrayBorder
        addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(1)
        }
        
        label = UILabel()
        addSubview(label)
        label.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.width.equalTo(80)
        }
        label.font = UIFont.ionicon(of: 16)
        label.textColor = Theme.textColor.black
        setCode(code: "+86")
        
        textField = UITextField()
        addSubview(textField)
        textField.snp.makeConstraints { (make) in
            make.leading.equalTo(label.snp.trailing)
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        textField.clipsToBounds = true
        textField.setFont(16)
        textField.setTextColor(Theme.textColor.black)
        textField.placeholder = "请输入手机号"
        textField.keyboardType = .numberPad
    }
    
    func setCode(code: String) {
        label.text = code + " " + String.ionicon(with: .iosArrowDown)
    }
    
}

class VerifyCodeView: UIView {
    
    var textField: UITextField!
    var button: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        let line = UIView()
        line.backgroundColor = Theme.color.lightGrayBorder
        addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(1)
        }
        
        button = UIButton()
        addSubview(button)
        button.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(100)
        }
        button.setTitle("获取验证码", for: .normal)
        button.setTitleColor(Theme.textColor.black, for: .normal)
        button.setTitleColor(Theme.textColor.gray, for: .highlighted)
        button.titleLabel?.font = Theme.font.text.withSize(14)
        
        textField = UITextField()
        addSubview(textField)
        textField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalTo(button.snp.leading)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        textField.clipsToBounds = true
        textField.setFont(16)
        textField.setTextColor(Theme.textColor.black)
        textField.placeholder = "请输入验证码"
        textField.keyboardType = .numberPad
    }
    
}
