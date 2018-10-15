//
//  LoginViewController.swift
//  yard
//
//  Created by wen on 2018/4/17.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ExtensionKit
import Toast_Swift

class LoginViewController: UIViewController {
    
    var navigationBar: UINavigationBar!
    var logoImage: UIImageView!
    var loginBox: UIView!
    var usernameTextField: UITextField!
    var passwordTextField: UITextField!
    var loginButton: UIButton!
    
    var signupStackView: UIStackView!
    var signupLabel: UILabel!
    var forgetLabel: UILabel!
    
    var loading = false
    var didDisappear: ((Bool) -> Void)?
    
    var isChangeFocus: Bool = false
    var loginBoxFrame: (normal: CGRect, focus: CGRect) = (.zero, .zero)
    
    static func present() {
        if var topController = UIApplication.shared.keyWindow?.rootViewController {
            while let presentedViewController = topController.presentedViewController {
                topController = presentedViewController
            }
            topController.present(LoginViewController(), animated: true, completion: nil)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        listen()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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
        
        unlisten()
    }
    
    func listen() {
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleKeyboardWillShow), name: .UIKeyboardWillShow, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleKeyboardWillHide), name: .UIKeyboardWillHide, object: nil)
    }
    
    func unlisten() {
        NotificationCenter.default.removeObserver(self, name: .UIKeyboardWillShow, object: nil)
        NotificationCenter.default.removeObserver(self, name: .UIKeyboardWillHide, object: nil)
    }
    
    func initView() {
        
        view.backgroundColor = Theme.color.whiteBackgroundAlpha
        view.frame = CGRect(origin: CGPoint.zero, size: DeviceInfo.resolution)
        
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.shadowImage = UIImage()
        
        let backButton = Shaper.addCloseButton(navigationBar)
        backButton.action = #selector(self.goBack)
        
        logoImage = UIImageView(frame: CGRect(
            x: (view.frame.width - 300) / 2,
            y: Consts.height.navigationBar + 40,
            width: 300, height: 100)
        )
        view.addSubview(logoImage)
        logoImage.backgroundColor = Theme.color.grayBackground
        logoImage.layer.opacity = 1
        
        initLoginBox()
        
        view.bringSubview(toFront: navigationBar)
    }
    
    func initLoginBox() {
        let boxWidth = min(300, DeviceInfo.resolution.width - 64)
        loginBoxFrame.normal = CGRect(
            x: (view.frame.width - boxWidth) / 2,
            y: logoImage.frame.maxY + 40,
            width: boxWidth,
            height: 200
        )
        loginBoxFrame.focus = CGRect(
            x: (view.frame.width - boxWidth) / 2,
            y: logoImage.frame.maxY - 40,
            width: boxWidth,
            height: 200
        )
        loginBox = UIView(frame: loginBoxFrame.normal)
        view.addSubview(loginBox)
        
        usernameTextField = UITextField(frame: CGRect(origin: CGPoint.zero, size: CGSize(width: DeviceInfo.resolution.width, height: 36)))
        loginBox.addSubview(usernameTextField)
        usernameTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(4)
            make.trailing.equalToSuperview().inset(4)
            make.top.equalToSuperview()
            make.height.equalTo(36)
        }
        usernameTextField.keyboardType = .asciiCapable
        usernameTextField.autocapitalizationType = .none
        usernameTextField.autocorrectionType = .no
        usernameTextField.placeholder = "用户名/手机号/邮箱"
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
        
        let signupView = UIView()
        let forgetView = UIView()
        
        signupStackView = UIStackView(arrangedSubviews: [signupView, forgetView])
        loginBox.addSubview(signupStackView)
        signupStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(loginButton.snp.bottom).offset(16)
            make.height.equalTo(32)
        }
        signupStackView.axis = .horizontal
        signupStackView.distribution = .fillEqually
        signupStackView.spacing = 0
        
        let splitView = UIView()
        loginBox.addSubview(splitView)
        splitView.snp.makeConstraints { make in
            make.center.equalTo(signupStackView)
            make.width.equalTo(1)
            make.height.equalTo(12)
        }
        splitView.backgroundColor = Theme.color.darkBorder
        
        signupLabel = UILabel()
        signupView.addSubview(signupLabel)
        signupLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        signupLabel.setFont(15)
        signupLabel.setTextColor(Theme.textColor.green)
        signupLabel.text = "注册用户"
        
        forgetLabel = UILabel()
        forgetView.addSubview(forgetLabel)
        forgetLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
        }
        forgetLabel.setFont(15)
        forgetLabel.setTextColor(Theme.textColor.gray)
        forgetLabel.text = "忘记密码"
    }
    
    func styleTextField(_ textField: UITextField) {
        textField.layer.addBorder(Theme.color.lightGrayBorder, edge: .bottom)
        textField.clipsToBounds = true
        textField.setFont(14)
        textField.setTextColor(Theme.textColor.black)
        textField.tintColor = Theme.color.green
    }
    
    @objc func goBack() {
        self.dismiss(animated: true, completion: nil)
    }
    
    func resignTextFieldsFirstResponder() {
        if usernameTextField.isFirstResponder {
            usernameTextField.resignFirstResponder()
        }
        if passwordTextField.isFirstResponder {
            passwordTextField.resignFirstResponder()
        }
    }
    
    @objc
    func handleKeyboardWillShow() {
        logoImage.layer.opacity = 0
        loginBox.frame = loginBoxFrame.focus
    }
    
    @objc
    func handleKeyboardWillHide() {
        logoImage.layer.opacity = 1
        loginBox.frame = loginBoxFrame.normal
    }
    
    @objc func handleLoginButton() {
        if verifyTextField() {
            login(username: usernameTextField.text!, password: passwordTextField.text!)
            return
        }
    }
    
    func verifyTextField() -> Bool {
        var verified = false
        if let username = usernameTextField.text, let password = passwordTextField.text {
            if username.contains("@") && password.count >= 6 {
                verified = true
            }
        }
        return verified
    }
    
    func login(username: String, password: String) {
        if loading { return }
        loading = true
        _ = AuthServive.login(username: username, password: password).then { user -> Void in
            AuthServive.user = user
            _ = user.save()
            NotificationCenter.default.post(name: NotificationName.auth.loginSuccess, object: nil)
            self.goBack()
        }.catch(execute: { (error) in
            var style = ToastStyle()
            style.backgroundColor = Theme.color.toastBackground
            self.view.makeToast("  " + error.localizedDescription + "  ", duration: 2, point: CGPoint(x: self.view.frame.width / 2, y: self.view.frame.height / 2 - 120), title: nil, image: nil, style: style, completion: nil)
        }).always {
            self.loading = false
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
