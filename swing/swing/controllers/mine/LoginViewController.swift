//
//  LoginViewController.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit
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
    private var isSwitchingMode = false
    private var appleAuthController: ASAuthorizationController?
    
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
        guard isBeingDismissed || (navigationController?.isBeingDismissed ?? false) else {
            return
        }
        timer?.invalidate()
        timer = nil
        if let _ = AuthServive.user {
            SocketService.emitBadge()
            didDisappear?(true)
        } else {
            didDisappear?(false)
        }
    }
    
    func initView() {
        initNavigationBar(withBack: false)
        Shaper.setNavigationBarClear(navigationBar)
        navigationBar.snp.updateConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(12)
        }
        
        let backButton = Shaper.addCloseButton(navigationBar, action: #selector(self.goBack), isRight: true)
        self.backButton = backButton
        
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
            make.width.equalTo(socialLoginView.preferredWidth)
            make.height.equalTo(76)
        }
        socialLoginView.didSelect = handleSocialLogin
    }
    
    func renderForMode() {
        let isLogin = mode == "login"
        titleLabel.text = isLogin ? "验证码登录" : "帐号密码登录"
        
        goLoginButton.isHidden = isLogin
        usernameTextField.isHidden = isLogin
        passwordTextField.isHidden = isLogin
        forgetButton.isHidden = isLogin
        
        goRegisterButton.isHidden = !isLogin
        tipsTextView.isHidden = !isLogin
        mobileView.isHidden = !isLogin
        codeView.isHidden = !isLogin
        socialLoginView.isHidden = !isLogin
        
        updateLoginButtonState()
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
        appleAuthController = authorizationController
        authorizationController.performRequests()
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        if let window = self.view.window {
            return window
        }
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? UIWindow()
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        appleAuthController = nil
        switch authorization.credential {
        case let appleIDCredential as ASAuthorizationAppleIDCredential:
            
            // Create an account in your system.
            var data = [String: String]()
            data["uid"] = appleIDCredential.user
            if let fullName = appleIDCredential.fullName {
                let displayName = [fullName.familyName, fullName.givenName]
                    .compactMap { $0 }
                    .joined()
                if !displayName.isEmpty {
                    data["username"] = displayName
                }
            }
            if let email = appleIDCredential.email {
                data["email"] = email
            }
            if let identityToken = appleIDCredential.identityToken,
               let token = String(data: identityToken, encoding: .utf8) {
                data["token"] = token
            }
            
            self.loginWithSocial(type: "Apple", data: data)
        
        case let passwordCredential as ASPasswordCredential:
        
            // Sign in using an existing iCloud Keychain credential.
            var data = [String: String]()
            data["uid"] = passwordCredential.user
//            let password = passwordCredential.password
            self.loginWithSocial(type: "Apple", data: data)
            
        default:
            break
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        appleAuthController = nil
        let nsError = error as NSError
        print("[AppleSignIn] error domain=\(nsError.domain) code=\(nsError.code) desc=\(nsError.localizedDescription)")
        
        if nsError.code == ASAuthorizationError.canceled.rawValue {
            return
        }
        
        var errorStr = "Apple 登录失败，请重试"
        switch nsError.code {
        case ASAuthorizationError.failed.rawValue:
            errorStr = "Apple 授权请求失败"
        case ASAuthorizationError.invalidResponse.rawValue:
            errorStr = "Apple 授权请求无响应"
        case ASAuthorizationError.notHandled.rawValue:
            errorStr = "未能处理 Apple 授权请求"
        case ASAuthorizationError.notInteractive.rawValue:
            errorStr = "无法弹出 Apple 授权界面，请重试"
        case ASAuthorizationError.unknown.rawValue:
            errorStr = "Apple 授权失败，请检查设备 Apple ID 登录状态或重试"
        default:
            break
        }
        self.toast(message: errorStr, type: .error)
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
        switchMode(to: "register")
    }
    
    @objc
    func handleGoLoginButton() {
        switchMode(to: "login")
    }
    
    private func flipTransform(base: CATransform3D, angle: CGFloat) -> CATransform3D {
        var perspective = base
        perspective.m34 = -1.0 / 1000.0
        return CATransform3DRotate(perspective, angle, 0, 1, 0)
    }
    
    private func makeFlipKeyframes(base: CATransform3D, from startAngle: CGFloat, to endAngle: CGFloat, easeIn: Bool, steps: Int = 24) -> [NSValue] {
        return (0...steps).map { i in
            let t = CGFloat(i) / CGFloat(steps)
            let eased = easeIn ? (t * t) : (1.0 - (1.0 - t) * (1.0 - t))
            let angle = startAngle + (endAngle - startAngle) * eased
            return NSValue(caTransform3D: flipTransform(base: base, angle: angle))
        }
    }
    
    private func switchMode(to nextMode: String) {
        guard mode != nextMode, !isSwitchingMode else { return }
        resignTextFieldsFirstResponder()
        mode = nextMode
        
        // Flip the modal sheet's presentedView directly in 3D over the dimming backdrop
        // using sampled CAKeyframeAnimations so the underlying view remains visible
        // without CoreAnimation matrix-decomposition double-flip artifacts.
        let container = navigationController?.presentationController?.presentedView ?? navigationController?.view ?? view!
        let originalTransform = container.layer.transform
        let originalZPosition = container.layer.zPosition
        let direction: CGFloat = nextMode == "register" ? -1 : 1
        let midAngle = direction * (.pi / 2 - 0.001)
        let halfDuration: CFTimeInterval = 0.22
        
        isSwitchingMode = true
        container.isUserInteractionEnabled = false
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        container.layer.zPosition = max(container.bounds.width, 500)
        container.layer.transform = flipTransform(base: originalTransform, angle: midAngle)
        
        let firstHalf = CAKeyframeAnimation(keyPath: "transform")
        firstHalf.values = makeFlipKeyframes(base: originalTransform, from: 0, to: midAngle, easeIn: true)
        firstHalf.duration = halfDuration
        firstHalf.calculationMode = .linear
        
        CATransaction.setCompletionBlock { [weak self, weak container] in
            guard let self = self, let container = container else {
                self?.isSwitchingMode = false
                return
            }
            
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            self.renderForMode()
            container.layer.transform = originalTransform
            
            let secondHalf = CAKeyframeAnimation(keyPath: "transform")
            secondHalf.values = self.makeFlipKeyframes(base: originalTransform, from: -midAngle, to: 0, easeIn: false)
            secondHalf.duration = halfDuration
            secondHalf.calculationMode = .linear
            
            CATransaction.setCompletionBlock { [weak self, weak container] in
                if let container = container {
                    CATransaction.begin()
                    CATransaction.setDisableActions(true)
                    container.layer.transform = originalTransform
                    container.layer.zPosition = originalZPosition
                    CATransaction.commit()
                    container.isUserInteractionEnabled = true
                }
                self?.isSwitchingMode = false
            }
            
            container.layer.add(secondHalf, forKey: "loginFlipSecondHalf")
            CATransaction.commit()
        }
        
        container.layer.add(firstHalf, forKey: "loginFlipFirstHalf")
        CATransaction.commit()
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
        switch target {
        case .Weixin:
            SocialAuthManager.shared.loginWithWeChat(from: self) { [weak self] result in
                self?.handleSocialAuthResult(target: target, result: result)
            }
        case .Weibo:
            SocialAuthManager.shared.loginWithWeibo { [weak self] result in
                self?.handleSocialAuthResult(target: target, result: result)
            }
        case .QQ:
            SocialAuthManager.shared.loginWithQQ { [weak self] result in
                self?.handleSocialAuthResult(target: target, result: result)
            }
        case .Apple:
            self.handleAppleLogin()
        default:
            break
        }
    }

    private func handleSocialAuthResult(target: ShareTarget, result: Result<[String: String], SocialAuthError>) {
        switch result {
        case .success(let data):
            self.loginWithSocial(type: target.rawValue, data: data)
        case .failure(let error):
            if case .cancelled = error {
                return
            }
            self.toast(message: error.localizedDescription, type: .error)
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
        updateLoginButtonState()
    }
    
    private func updateLoginButtonState() {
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
    
    var items: [ShareButtonDataItem] = []
    var buttons: [UIButton] = []
    var stackView: UIStackView!
    var titleLabel: UILabel!
    
    let buttonSize: CGSize = CGSize(width: 36, height: 36)
    let buttonSpacing: CGFloat = 28
    var didSelect: ((ShareTarget) -> Void)?

    var preferredWidth: CGFloat {
        guard !items.isEmpty else { return 120 }
        let buttonsWidth = buttonSize.width * CGFloat(items.count)
            + CGFloat(max(0, items.count - 1)) * buttonSpacing
        return max(120, buttonsWidth)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        let candidates = [
            ShareButtonDataItem(title: "微信", target: .Weixin, color: Theme.textColor.green, image: UIImage(named: "wx_128")),
            ShareButtonDataItem(title: "微博", target: .Weibo, color: Theme.color.red, image: UIImage(named: "weibo_128")),
            ShareButtonDataItem(title: "QQ", target: .QQ, color: Theme.color.blue, image: UIImage(named: "qq_128")),
            ShareButtonDataItem(title: "Apple", target: .Apple, color: Theme.color.blackWithTheme, image: UIImage(systemName: "apple"))
        ]
        items = candidates.filter { SocialAuthManager.shared.shouldShowLoginButton(for: $0.target) }
        
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .equalSpacing
        stackView.spacing = buttonSpacing
        addSubview(stackView)
        stackView.snp.makeConstraints { (make) in
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.height.equalTo(buttonSize.height)
        }

        for (index, item) in items.enumerated() {
            let button = UIButton()
            button.snp.makeConstraints { (make) in
                make.width.equalTo(buttonSize.width)
                make.height.equalTo(buttonSize.height)
            }
            
            button.backgroundColor = item.color
            button.setCornerRadius(buttonSize.width / 2)
            button.tag = index
            button.accessibilityLabel = item.title
            button.addTarget(self, action: #selector(handle(sender:)), for: .touchUpInside)
            
            if (item.target == .Apple) {
                button.setTitle("", for: .normal)
                button.setFont(28)
                button.setTextColor(Theme.color.whiteWithTheme)
            } else {
                setButtonImage(button: button, item: item)
            }
            
            stackView.addArrangedSubview(button)
            buttons.append(button)
        }
        
        if !buttons.isEmpty {
            titleLabel = UILabel()
            addSubview(titleLabel)
            titleLabel.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.bottom.equalTo(stackView.snp.top).offset(-20)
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
