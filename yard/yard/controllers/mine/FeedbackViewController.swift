//
//  FeedbackViewController.swift
//  yard
//
//  Created by wen on 2018/12/24.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import KMPlaceholderTextView

class FeedbackViewController: BaseViewController {
    
    var usernameTextField: UITextField!
    var contentTextView: KMPlaceholderTextView!
    var borderView: UIView!
    var imageView: UIImageView?
    var imageMaskView: UIView?
    var imageCloseLabel: UILabel?
    var image: UIImage?
    var keyboardVisible = false
    var type = 1
    var placeholder = ""
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var errorView: UIView!
    
    var sending = false
    
    var withImage: Bool {
        get {
            return false
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyBoardWillShow(notification:)), name: NSNotification.Name.UIKeyboardWillShow, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyBoardDidHide(notification:)), name: NSNotification.Name.UIKeyboardDidHide, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIKeyboardWillShow, object: nil)
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIKeyboardDidHide, object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        _ = Utils.setTimeout(0.2, block: {
            self.contentTextView.becomeFirstResponder()
        })
    }
    
    func initView() {
        title = "意见反馈"
        initNavigationBar(title: title!, withBack: false)
        _ = Shaper.addCloseButton(navigationBar, action: #selector(close))
        
        let sendImage = UIImage.ionicon(with: .iosPaperPlane, textColor: UIColor.orange, size: CGSize(width: 24, height: 24))
        let sendButton = UIBarButtonItem(
            image: sendImage, style: .plain, target: self, action: #selector(self.send)
        )
        sendButton.tintColor = Theme.color.tint
        navigationBar?.topItem?.rightBarButtonItem = sendButton
        
        usernameTextField = UITextField(frame: CGRect(x: 0, y: 0, width: view.frame.width - 8, height: 44))
        
        view.addSubview(usernameTextField)
        usernameTextField.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(usernameTextField.frame.height)
        }
        usernameTextField.text = AuthServive.user?.username
        usernameTextField.font = UIFont.systemFont(ofSize: 16)
        usernameTextField.textColor = Theme.textColor.black
        usernameTextField.placeholder = "用户名"
        usernameTextField.isUserInteractionEnabled = false
        
        borderView = UIView()
        view.addSubview(borderView)
        borderView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(4)
            make.trailing.equalToSuperview().inset(4)
            make.top.equalTo(usernameTextField.snp.bottom)
            make.height.equalTo(0.6)
        }
        borderView.backgroundColor = Theme.textColor.lightGray.withAlphaComponent(0.4)
        
        if withImage {
            let imageViewHeight: CGFloat = 110
            imageView = UIImageView()
            view.addSubview(imageView!)
            imageView!.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(12)
                make.height.equalTo(imageViewHeight)
                make.width.equalTo(80)
                make.bottom.equalToSuperview().inset(16)
            }
            imageView?.image = image
            imageView?.contentMode = .scaleAspectFill
            imageView?.clipsToBounds = true
            
            imageMaskView = UIView()
            view.addSubview(imageMaskView!)
            imageMaskView!.snp.makeConstraints { (make) in
                make.edges.equalTo(imageView!)
            }
            imageMaskView?.backgroundColor = UIColor.black.withAlphaComponent(0.1)
            
            imageCloseLabel = UILabel()
            view.addSubview(imageCloseLabel!)
            imageCloseLabel!.snp.makeConstraints { (make) in
                make.centerX.equalTo(imageMaskView!.snp.trailing).offset(-4)
                make.centerY.equalTo(imageMaskView!.snp.top).offset(4)
                make.width.equalTo(20)
                make.height.equalTo(20)
            }
            imageCloseLabel?.font = UIFont.ionicon(of: 16)
            imageCloseLabel?.textAlignment = .center
            imageCloseLabel?.textColor = UIColor.white.withAlphaComponent(0.8)
            imageCloseLabel?.text = String.ionicon(with: .iosClose)
            imageCloseLabel?.layer.cornerRadius = 10
            imageCloseLabel?.layer.masksToBounds = true
            imageCloseLabel?.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            
            let tap = UITapGestureRecognizer(target: self, action: #selector(self.removeImage))
            imageCloseLabel?.isUserInteractionEnabled = true
            imageCloseLabel?.addGestureRecognizer(tap)
        }
        
        
        contentTextView = KMPlaceholderTextView()
        view.addSubview(contentTextView)
        contentTextView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(borderView.snp.bottom)
            
            if withImage {
                make.bottom.equalTo(imageView!.snp.top).offset(-16)
            } else {
                make.bottom.equalToSuperview().inset(16)
            }
        }
        contentTextView.font = UIFont.systemFont(ofSize: 16)
        contentTextView.textColor = Theme.textColor.black
        contentTextView.isEditable = true
        contentTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        contentTextView.placeholder = placeholder
        contentTextView.clipsToBounds = true
        
        errorView = UIView()
        view.addSubview(errorView)
        errorView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(20)
            make.width.equalTo(100)
            make.height.equalTo(80)
        }
        errorView.backgroundColor = Theme.color.grayBackground
        errorView.layer.cornerRadius = 4
        errorView.layer.masksToBounds = true
        errorView.isHidden = true
        errorView.layer.opacity = 0
        
        let errorIconLabel = UILabel()
        errorView.addSubview(errorIconLabel)
        errorIconLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(8)
        }
        errorIconLabel.font = UIFont.ionicon(of: 36)
        errorIconLabel.textColor = Theme.textColor.red
        errorIconLabel.text = String.ionicon(with: .iosAlert)
        
        let errorTextLabel = UILabel()
        errorView.addSubview(errorTextLabel)
        errorTextLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().inset(8)
        }
        errorTextLabel.font = UIFont.systemFont(ofSize: 16)
        errorTextLabel.textColor = Theme.textColor.red
        errorTextLabel.text = "发送失败"
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }
    
    func renderErrorView() {
        errorView.snp.updateConstraints { (make) in
            make.top.equalTo(navigationBar.snp.bottom).offset(80)
        }
        errorView.isHidden = false
        
        UIView.animate(withDuration: 0.4, animations: {
            self.view.layoutIfNeeded()
            self.errorView.layer.opacity = 1
        }, completion: { bool in
            _ = Utils.setTimeout(2, block: {
                self.hideErrorView()
            })
        })
    }
    
    func hideErrorView() {
        UIView.animate(withDuration: 0.4, animations: {
            self.errorView.layer.opacity = 0
        }, completion: { bool in
            self.errorView.isHidden = true
            self.errorView.snp.updateConstraints { (make) in
                make.top.equalTo(self.navigationBar.snp.bottom).offset(20)
            }
        })
    }
    
    @objc func keyBoardWillShow(notification: NSNotification) {
        if keyboardVisible {
            return
        }
        keyboardVisible = true
        if let info = notification.userInfo {
            let keyboardFrame: CGRect = (info[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
            imageView?.snp.updateConstraints({ (make) in
                make.bottom.equalToSuperview().inset(16 + keyboardFrame.height)
            })
            UIView.animate(withDuration: 0.2, animations: {
                self.view.layoutIfNeeded()
            })
        }
    }
    
    @objc func keyBoardDidHide(notification: NSNotification) {
        keyboardVisible = false
    }
    
    @objc func removeImage() {
        UIView.animate(withDuration: 0.2, animations: {
            self.imageView?.layer.opacity = 0
            self.imageMaskView?.layer.opacity = 0
            self.imageCloseLabel?.layer.opacity = 0
        }, completion: {done in
            self.imageView?.snp.updateConstraints({ (make) in
                make.height.equalTo(0)
            })
            self.imageView?.image = nil
            self.imageView?.isHidden = true
            self.imageMaskView?.isHidden = true
            self.imageCloseLabel?.isHidden = true
        })
    }
    
    @objc
    func close() {
        usernameTextField.resignFirstResponder()
        contentTextView.resignFirstResponder()
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func send() {
        if sending {
            return
        }
        sending = true
        
//        let params: [String: Any] = [
//            "username": AuthService.userInfo["username"] ?? "",
//            "msg": contentTextView.text ?? "",
//            "version": Config.version,
//            "type": type
//        ]
//        loadingView.toggle(true)
//        MineService.sendFeedbackData(params: params, image: imageView.image).then{ result -> Void in
//            if (result) {
//                self.goBack()
//            } else {
//                self.renderErrorView()
//            }
//            }.catch{err in
//                self.renderErrorView()
//            }.always {
//                self.sending = false
//                self.loadingView.toggle(false)
//        }
    }
}
