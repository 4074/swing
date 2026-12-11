//
//  InputEditorViewController.swift
//  yard
//
//  Created by wen on 2018/9/6.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class InputEditorViewController: BaseViewController {
    var inputEditor: InputEditor!
    var inputEditorButton: UIButton?
    var inputEditorMaskView: UIView!
    var keyboardHeight: CGFloat = 0
    
    var shouldListenKeyboard: Bool = false
    var hasListen: Bool = false
    var originY: CGFloat = 0
    var originHeight: CGFloat = 0
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if shouldListenKeyboard && !hasListen {
            hasListen = true
            listenKeyboard()
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        if shouldListenKeyboard {
            hasListen = false
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        }
    }
    
    func initEditor(y: CGFloat, height: CGFloat = 46, visible: Bool = false) {
        originY = y - height
        originHeight = height
        
        inputEditorMaskView = UIView()
        view.addSubview(inputEditorMaskView)
        inputEditorMaskView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleMaskView))
        inputEditorMaskView.addGestureRecognizer(tap)
        inputEditorMaskView.isHidden = true
        
        inputEditor = InputEditor(frame: CGRect(x: 0, y: originY, width: view.frame.width, height: originHeight))
        let inputEditorMask = UIView()
        inputEditor.addSubview(inputEditorMask)
        inputEditorMask.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(inputEditor.snp.bottom)
            make.height.equalTo(20)
        }
        inputEditorMask.backgroundColor = Theme.color.content
        inputEditor.isHidden = !visible
        inputEditor.heightDidChange = inputHeightDidChange
        inputEditor.didSend = inputDidSend
        inputEditor.autoHidden = !visible
        view.addSubview(inputEditor)
        
        if visible {
            inputEditorButton = UIButton()
            view.addSubview(inputEditorButton!)
            inputEditorButton?.snp.makeConstraints { (make) in
                make.edges.equalTo(inputEditor)
            }
            inputEditorButton?.addTarget(self, action: #selector(handleButton), for: .touchUpInside)
        }
        
        listenKeyboard()
    }
    
    @objc
    func handleButton() {
        displayEditor()
    }
    
    func listenKeyboard() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc
    func handleKeyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            keyboardHeight = keyboardSize.height
            keyboardWillShow(height: keyboardHeight)
            inputEditor.frame.origin.y = view.frame.height - keyboardSize.height - inputEditor.frame.height
        }
    }
    
    @objc
    func handleKeyboardWillHide(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            keyboardHeight = keyboardSize.height
            inputEditor.frame.origin.y = originY
        }
        inputWillHide()
    }
    
    @objc
    func handleMaskView() {
        inputEditorButton?.isHidden = false
        inputEditorMaskView.isHidden = true
        inputEditor.textView.resignFirstResponder()
    }
    
    func displayEditor() {
        inputEditorButton?.isHidden = true
        inputEditorMaskView.isHidden = false
        inputEditor.isHidden = false
        inputEditor.textView.becomeFirstResponder()
    }
    
    func inputHeightDidChange(_ height: CGFloat, _ line: Int) {
        UIView.animate(withDuration: 0.2) {
            self.inputEditor.frame = CGRect(x: 0, y: self.view.frame.height - self.keyboardHeight - height, width: self.inputEditor.frame.width, height: height)
        }
    }
    
    func keyboardWillShow(height: CGFloat) {
        
    }
    
    func inputWillHide() {
        inputEditorButton?.isHidden = false
        inputEditorMaskView.isHidden = true
        
    }
    
    func inputDidSend(_ text: String) {
        
    }
}
