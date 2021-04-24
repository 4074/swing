//
//  LoginViewController.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit
import OpenShare
import AuthenticationServices

class LoginViewController: BaseViewController, UIGestureRecognizerDelegate, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    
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
    
    var socialLoginView: SocialLoginView!
    
    var didDisappear: ((Bool) -> Void)?
    
    var isChangeFocus: Bool = false
    var loginBoxFrame: (normal: CGRect, focus: CGRect) = (.zero, .zero)
    
    var mode = "login"
    var didRegister: ((User) -> Void)?
    var didBack: (() -> Void)?
    
    var timer: Timer?
    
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
        Shaper.setNavigationBarClear(navigationBar)
        
        let backButton = Shaper.addCloseButton(navigationBar)
        backButton.action = #selector(self.goBack)
        
        initLoginBox()
//        renderAppleLoginButton()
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
        titleLabel.textColor = Theme.textColor.b1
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
        tipsTextView.backgroundColor = .clear
        tipsTextView.linkTextAttributes = [
            NSAttributedString.Key.foregroundColor: Theme.textColor.link
        ]
        tipsTextView.delegate = self
        
        let tipsStyle = NSMutableParagraphStyle()
        tipsStyle.alignment = .center
        
        let tips = NSMutableAttributedString(string: "注册即代表同意 诗芸使用协议、隐私政策", attributes: [
            NSAttributedString.Key.foregroundColor: Theme.textColor.b2,
            NSAttributedString.Key.font: Theme.font.text.withSize(14),
            NSAttributedString.Key.paragraphStyle: tipsStyle
            ])
        tips.addAttribute(NSAttributedString.Key.link, value: "agreement:login", range: NSRange(location: 8, length: 7))
        tips.addAttribute(NSAttributedString.Key.link, value: "privacy:login", range: NSRange(location: 15, length: 4))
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
        loginButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.3)
        loginButton.isEnabled = false
        loginButton.setTitle("登录", for: .normal)
        loginButton.setFont(16)
        loginButton.setTextColor(Theme.textColor.w1.withAlphaComponent(0.6))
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
        goRegisterButton.setTextColor(Theme.textColor.b2)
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
        forgetButton.setTextColor(Theme.textColor.b2)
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
        goLoginButton.setTextColor(Theme.textColor.b2)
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
        mobileView.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
        codeView = VerifyCodeView()
        loginBox.addSubview(codeView)
        codeView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(mobileView.snp.bottom).offset(16)
            make.height.equalTo(48)
        }
        codeView.button.addTarget(self, action: #selector(handleCodeButton), for: .touchUpInside)
        codeView.textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
        socialLoginView = SocialLoginView()
        view.addSubview(socialLoginView)
        socialLoginView.snp.makeConstraints { (make) in
            make.bottom.equalToSuperview().inset(Consts.height.bottomBar + 40)
            make.centerX.equalToSuperview()
            make.width.equalTo(
                socialLoginView.buttonSize.width * CGFloat(socialLoginView.items.count)
                + CGFloat(socialLoginView.items.count - 1) * 32
            )
            make.height.equalTo(60)
        }
        socialLoginView.didSelect = handleSocialLogin
    }
    
    func renderForMode() {
        if mode == "login" {
            titleLabel.text = "验证码登录"
            goLoginButton.isHidden = true
            
            usernameTextField.isHidden = true
            passwordTextField.isHidden = true
            forgetButton.isHidden = true
            
        } else if mode == "register" {
            titleLabel.text = "帐号密码登录"
            goRegisterButton.isHidden = true
            tipsTextView.isHidden = true
            
            mobileView.isHidden = true
            codeView.isHidden = true
            socialLoginView.isHidden = true
        }
    }
    
//    func renderAppleLoginButton() {
//        let rect = CGRect(x: 0, y: 0, width: 160, height: 44)
//        let appleLoginButton = ASAuthorizationAppleIDButton(type: .signIn, style: .whiteOutline)
//        view.addSubview(appleLoginButton)
//        appleLoginButton.snp.makeConstraints { (make) in
//            make.top.equalTo(socialLoginView.snp.top).offset(-144)
//            make.centerX.equalToSuperview()
//            make.width.equalTo(rect.width)
//            make.height.equalTo(rect.height)
//        }
//        appleLoginButton.addTarget(self, action: #selector(handleAppleLogin(sender:)), for: .touchUpInside)
//    }
    
    func handleAppleLogin() {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return self.view.window!
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        switch authorization.credential {
        case let appleIDCredential as ASAuthorizationAppleIDCredential:
            
            // Create an account in your system.
            var data = [String: String]()
            data["uid"] = appleIDCredential.user
            if let fullName = appleIDCredential.fullName {
                data["username"] = fullName.givenName
            }
            if let email = appleIDCredential.email {
                data["email"] = email
            }
            if let token = String.init(data: appleIDCredential.identityToken ?? Data(), encoding: .utf8) {
                data["token"] = token
            }
            
            self.loginWithSocial(type: "Apple", data: data)
        
        case let passwordCredential as ASPasswordCredential:
        
            // Sign in using an existing iCloud Keychain credential.
            let username = passwordCredential.user
            let password = passwordCredential.password
            
            // For the purpose of this demo app, show the password credential as an alert.
            DispatchQueue.main.async {
//                self.showPasswordCredentialAlert(username: username, password: password)
            }
            
        default:
            break
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        var errorStr : String?
        switch (error as NSError).code {
            case ASAuthorizationError.canceled.rawValue :
                errorStr = "用户取消了授权请求"
            case ASAuthorizationError.failed.rawValue :
                errorStr = "授权请求失败"
            case ASAuthorizationError.invalidResponse.rawValue :
                errorStr = "授权请求无响应"
            case ASAuthorizationError.notHandled.rawValue :
                errorStr = "未能处理授权请求"
            case ASAuthorizationError.unknown.rawValue :
                errorStr = "授权请求失败原因未知"
        default:
            break
        }
        if let str = errorStr {
             print(str)
        }
    }
    
    func styleTextField(_ textField: UITextField) {
        textField.layer.addBorder(Theme.color.separator.dark, edge: .bottom)
        textField.clipsToBounds = true
        textField.setFont(14)
        textField.setTextColor(Theme.textColor.b1)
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
                register(mobile: mobileView.textField.text ?? "", code: codeView.textField.text ?? "")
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
            if Utils.isMobile(mobile) {
                result = mobile
            }
        }
        return result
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
        AuthServive.login(username: username, password: password).map{ user -> Void in
            self.handleLoginSuccess(user: user)
            }.catch({ (error) in
                self.toast(message: error.localizedDescription, type: .error)
            }).finally {
                self.view.hideLoadingView()
        }
    }
    
    func handleLoginSuccess(user: User) {
        AuthServive.user = user
        _ = user.save()
        NotificationCenter.default.post(name: NotificationName.auth.loginSuccess, object: nil)
        goBack()
    }
    
    func handleSocialLogin(target: ShareTarget) {
        if target == .QQ {
            if OpenShare.isQQInstalled() {
                OpenShare.qqAuth("诗芸", success: { (result) in
                    if let r = result {
                        var data = [String: String]()
                        for (k, v) in r {
                            if let s = v as? String {
                                data[k.description] = s
                            }
                        }
                        self.loginWithSocial(type: target.rawValue, data: data)
                    }
                    
                }) { (result, error) in
                    self.toast(message: "QQ登录失败，试试其他方式", type: .error)
                    print("fail")
                }
            } else {
                self.toast(message: "未安装QQ，请使用其他方式", type: .error)
            }
        } else if target == .Weibo {
            if OpenShare.isWeiboInstalled() {
                OpenShare.weiboAuth("诗芸", redirectURI: Share.WeiboRedirectURI, success: { (result) in
                    if let r = result {
                        var data = [String: String]()
                        for (k, v) in r {
                            if let s = v as? String {
                                data[k.description] = s
                            }
                        }
                        self.loginWithSocial(type: target.rawValue, data: data)
                    }
                }) { (result, error) in
                    self.toast(message: "微博登录失败，试试其他方式", type: .error)
                    print("fail")
                }
            } else {
                self.toast(message: "未安装微博，请使用其他方式", type: .error)
            }
        } else if target == .Apple {
            self.handleAppleLogin()
        }
    }
    
    func loginWithSocial(type: String, data: [String: String]) {
        view.showLoadingView()
        AuthServive.loginWithSocial(type: type, data: data).map{ user -> Void in
            self.handleLoginSuccess(user: user)
            }.catch({ (error) in
                self.toast(message: error.localizedDescription, type: .error)
            }).finally {
                self.view.hideLoadingView()
        }
    }
    
    func sendCode(mobile: String) {
        codeView.textField.becomeFirstResponder()
        AuthServive.sendCode(mobile: mobile, type: "login").map{ _ -> Void in
            self.renderCodeButton()
            }.catch{ error in
                self.toast(error: error)
        }
    }
    
    func renderCodeButton() {
        var second = 60
        
        codeView.button.setTitle("\(second)s后重新获取", for: .disabled)
        codeView.button.isEnabled = false
        
        timer?.invalidate()
        timer = Utils.setInterval(1) {
            second -= 1
            if second == 0 {
                self.timer?.invalidate()
                self.codeView.button.isEnabled = true
            } else {
                self.codeView.button.setTitle("\(second)s后重新获取", for: .disabled)
            }
        }
    }
    
    func register(mobile: String, code: String) {
        view.showLoadingView()
        AuthServive.register(mobile: mobile, code: code).map{ user -> Void in
            self.handleLoginSuccess(user: user)
            }.catch({ (error) in
                self.toast(message: error.localizedDescription, type: .error)
            }).finally {
                self.view.hideLoadingView()
        }
    }
    
    @objc
    func textFieldDidChange(_ textField: UITextField) {
        let verified = verifyTextField()
        if verified {
            loginButton.isEnabled = true
            loginButton.setTitleColor(Theme.textColor.w1, for: .normal)
            loginButton.backgroundColor = Theme.color.tint
        } else {
            loginButton.isEnabled = false
            loginButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.6), for: .normal)
            loginButton.backgroundColor = Theme.color.tint.withAlphaComponent(0.3)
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
        let controller = WebViewController()
        let mode = traitCollection.userInterfaceStyle == .dark ? "dark" : "light"
        controller.url = Config.host + "page/" + type + "?mode=" + mode
        self.navigationController?.pushViewController(controller, animated: true)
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
        line.backgroundColor = Theme.color.separator.dark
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
        label.textColor = Theme.textColor.b1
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
        textField.setTextColor(Theme.textColor.b1)
        textField.placeholder = "请输入手机号"
        textField.keyboardType = .numberPad
    }
    
    func setCode(code: String) {
        label.text = "   " + code //+ " " + String.ionicon(with: .iosArrowDown)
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
        line.backgroundColor = Theme.color.separator.dark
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
            make.width.equalTo(140)
        }
        button.setTitle("获取验证码", for: .normal)
        button.setTitleColor(Theme.textColor.b1, for: .normal)
        button.setTitleColor(Theme.textColor.b3, for: .disabled)
        button.setTitleColor(Theme.textColor.b3, for: .highlighted)
        button.contentHorizontalAlignment = .right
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
        textField.setTextColor(Theme.textColor.b1)
        textField.placeholder = "请输入验证码"
        textField.keyboardType = .numberPad
    }
    
}


class SocialLoginView: UIView {
    
    var items = [
        ShareButtonDataItem(title: "Apple", target: .Apple, color: Theme.color.blackWithTheme, image: UIImage(systemName: "apple"))
    ]
    var buttons: [UIButton] = []
    var titleLabel: UILabel!
    
    let buttonSize: CGSize = CGSize(width: 36, height: 36)
    var didSelect: ((ShareTarget) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        if OpenShare.isQQInstalled() {
            items.insert(ShareButtonDataItem(title: "QQ", target: .QQ, color: Theme.color.blue, image: UIImage(named: "qq_128")), at: 0)
        }
        
        if OpenShare.isWeiboInstalled() {
            items.insert(ShareButtonDataItem(title: "微博", target: .Weibo, color: Theme.color.red, image: UIImage(named: "weibo_128")), at: 0)
        }
        
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        for (index, item) in items.enumerated() {

            let button = UIButton()
            addSubview(button)
            button.snp.makeConstraints { (make) in
                make.bottom.equalToSuperview()
                make.width.equalTo(buttonSize.width)
                make.height.equalTo(buttonSize.height)
                if (
                    items.count == 1 && index == 0 || items.count == 3 && index == 1
                ) {
                    make.centerX.equalToSuperview()
                } else if index == 0 {
                    make.leading.equalToSuperview()
                } else {
                    make.trailing.equalToSuperview()
                }
            }
            
            button.backgroundColor = item.color
            button.setCornerRadius(buttonSize.width / 2)
            button.tag = index
            button.addTarget(self, action: #selector(handle(sender:)), for: .touchUpInside)
            
            if (item.target == .Apple) {
                button.setTitle("", for: .normal)
                button.setFont(28)
                button.setTextColor(Theme.color.whiteWithTheme)
            } else {
//                button.layer.opacity = 0.8
                setButtonImage(button: button, item: item)
            }
            
            buttons.append(button)
        }
        
        if let first = buttons.first {
            titleLabel = UILabel()
            addSubview(titleLabel)
            titleLabel.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.bottom.equalTo(first.snp.top).offset(-24)
            }
            titleLabel.font = Theme.font.text.withSize(14)
            titleLabel.textColor = Theme.textColor.b2
            titleLabel.text = "其他方式登录"
        }
    }
    
    func setButtonImage(button: UIButton, item: ShareButtonDataItem) {
        let buttonImage = item.image?.resize(to: CGSize(width: buttonSize.width * 0.6, height: buttonSize.height * 0.6))
        button.setImage(buttonImage, for: .normal)
        button.setImage(Shaper.setImageColor(image: buttonImage, color: .white), for: .highlighted)
    }
    
    @objc
    func handle(sender: UIButton) {
        if sender.tag < items.count {
            didSelect?(items[sender.tag].target)
        }
    }
    
}
