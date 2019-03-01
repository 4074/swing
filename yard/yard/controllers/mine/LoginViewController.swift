//
//  LoginViewController.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit

class LoginViewController: BaseViewController, UIGestureRecognizerDelegate {
    
    var titleLabel: UILabel!
    var tipsTextView: UITextView!
    var loginBox: UIView!
    var usernameTextField: UITextField!
    var passwordTextField: UITextField!
    var passwordAgainTextField: UITextField!
    var loginButton: UIButton!
    
    var goRegisterButton: UIButton!
    var forgetButton: UIButton!
    var goLoginButton: UIButton!
    
    var didDisappear: ((Bool) -> Void)?
    
    var isChangeFocus: Bool = false
    var loginBoxFrame: (normal: CGRect, focus: CGRect) = (.zero, .zero)
    
    var mode = "login"
    var didRegister: ((User) -> Void)?
    var didBack: (() -> Void)?
    
    static func present(parent: UIViewController? = nil, controller: LoginViewController? = nil) {
        var parent = parent
        if parent == nil {
            if var topController = UIApplication.shared.keyWindow?.rootViewController {
                while let presentedViewController = topController.presentedViewController {
                    topController = presentedViewController
                }
                parent = topController
            }
        }
        let c = controller ?? LoginViewController()
        let na = UINavigationController(rootViewController: c)
        na.isNavigationBarHidden = true
        na.modalTransitionStyle = .coverVertical
        
        parent?.present(na, animated: true, completion: nil)
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        initView()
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
            make.top.equalToSuperview().inset(32)
        }
        titleLabel.font = Theme.font.text.withSize(20)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.text = "登录诗芸"
        
        tipsTextView = UITextView()
        view.addSubview(tipsTextView)
        tipsTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(0)
            make.bottom.equalToSuperview().inset(32 + Consts.height.bottomBar)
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
            make.top.equalTo(titleLabel.snp.bottom).offset(48)
            make.height.equalTo(36)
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
            make.height.equalTo(36)
        }
        passwordTextField.isSecureTextEntry = true
        passwordTextField.placeholder = "密码"
        passwordTextField.delegate = self
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        passwordTextField.returnKeyType = .done
        styleTextField(passwordTextField)
        
        passwordAgainTextField = UITextField(frame: usernameTextField.frame)
        passwordAgainTextField.isHidden = true
        loginBox.addSubview(passwordAgainTextField)
        passwordAgainTextField.snp.makeConstraints { make in
            make.leading.equalTo(usernameTextField)
            make.trailing.equalTo(usernameTextField)
            make.top.equalTo(passwordTextField.snp.bottom).offset(16)
            make.height.equalTo(36)
        }
        passwordAgainTextField.isSecureTextEntry = true
        passwordAgainTextField.placeholder = "再次输入密码"
        passwordAgainTextField.delegate = self
        passwordAgainTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        passwordAgainTextField.returnKeyType = .done
        styleTextField(passwordAgainTextField)
        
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
            make.width.equalTo(64)
            make.height.equalTo(32)
        }
        goRegisterButton.titleLabel?.font = Theme.font.text.withSize(15)
        goRegisterButton.setTextColor(Theme.textColor.tint)
        goRegisterButton.setTitle("立即注册", for: .normal)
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
        goLoginButton.isHidden = true
        loginBox.addSubview(goLoginButton)
        goLoginButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.top.equalTo(loginButton.snp.bottom).offset(16)
            make.width.equalTo(96)
            make.height.equalTo(32)
        }
        goLoginButton.titleLabel?.font = Theme.font.text.withSize(15)
        goLoginButton.setTextColor(Theme.textColor.tint)
        goLoginButton.setTitle("帐号密码登录", for: .normal)
        goLoginButton.addTarget(self, action: #selector(handleGoLoginButton), for: .touchUpInside)
    }
    
    func renderForMode() {
        if mode == "login" {
            titleLabel.text = "登录诗芸"
            loginButton.setTitle("登录", for: .normal)
            goLoginButton.isHidden = true
            goRegisterButton.isHidden = false
            forgetButton.isHidden = false
            passwordAgainTextField.isHidden = true
            passwordTextField.returnKeyType = .done
            passwordTextField.text = ""
            tipsTextView.snp.updateConstraints { (make) in
                make.height.equalTo(0)
            }
            loginButton.snp.updateConstraints { (make) in
                make.top.equalTo(passwordTextField.snp.bottom).offset(32)
            }
        } else if mode == "register" {
            titleLabel.text = "注册帐号"
            loginButton.setTitle("注册", for: .normal)
            goLoginButton.isHidden = false
            goRegisterButton.isHidden = true
            forgetButton.isHidden = true
            passwordAgainTextField.isHidden = false
            passwordTextField.returnKeyType = .next
            passwordTextField.text = ""
            passwordAgainTextField.text = ""
            tipsTextView.snp.updateConstraints { (make) in
                make.height.equalTo(18)
            }
            loginButton.snp.updateConstraints { (make) in
                make.top.equalTo(passwordTextField.snp.bottom).offset(32 + 36 + 16)
            }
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
        if passwordAgainTextField.isFirstResponder {
            passwordAgainTextField.resignFirstResponder()
        }
    }
    
    @objc func handleLoginButton() {
        if verifyTextField() {
            if mode == "login" {
                login(username: usernameTextField.text!, password: passwordTextField.text!)
            } else if mode == "register" {
                if passwordTextField.text == passwordAgainTextField.text {
                    register(username: usernameTextField.text!, password: passwordTextField.text!)
                } else {
                    toast(message: "两次密码输入不一致", type: .error)
                }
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
        if let username = usernameTextField.text, let password = passwordTextField.text {
            if username.contains("@") && password.count >= 6 {
                verified = true
            }
            
            if mode == "register" {
                verified = verified && !(passwordAgainTextField.text ?? "").isEmpty
            }
        }
        
        return verified
    }
    
    @objc
    func handleGoRegisterButton() {
        let controller = LoginViewController()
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
    
    func register(username: String, password: String) {
//        view.showLoadingView()
//        _ = AuthServive.register(username: username, password: password).then { user -> Void in
//                self.toast(message: "注册成功，请直接登录", type: .success)
//                self.didRegister?(user)
//                Utils.setTimeout(1, block: {
//                    self.goParentController()
//                })
//            }.catch(execute: { (error) in
//                self.toast(message: error.localizedDescription, type: .error)
//            }).always {
//                self.view.hideLoadingView()
//        }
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

extension LoginViewController: UITextFieldDelegate {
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

extension LoginViewController: UITextViewDelegate {
    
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
