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
    var inputEditorMaskView: UIView!
    var keyboardHeight: CGFloat = 0
    
    var shouldListenKeyboard: Bool = false
    var hasListen: Bool = false
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if shouldListenKeyboard && hasListen {
            hasListen = true
            listenKeyboard()
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        if shouldListenKeyboard {
            hasListen = false
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIKeyboardWillShow, object: nil)
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIKeyboardWillHide, object: nil)
        }
    }
    
    func initEditor(y: CGFloat) {
        inputEditorMaskView = UIView()
        view.addSubview(inputEditorMaskView)
        inputEditorMaskView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleMaskView))
        inputEditorMaskView.addGestureRecognizer(tap)
        inputEditorMaskView.isHidden = true
        
        inputEditor = InputEditor(frame: CGRect(x: 0, y: y - 46, width: view.frame.width, height: 46))
        let inputEditorMask = UIView()
        inputEditor.addSubview(inputEditorMask)
        inputEditorMask.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(inputEditor.snp.bottom)
            make.height.equalTo(20)
        }
        inputEditorMask.backgroundColor = .white
        inputEditor.isHidden = true
        inputEditor.heightDidChange = inputHeightDidChange
        inputEditor.didSend = inputDidSend
        view.addSubview(inputEditor)
        
        listenKeyboard()
    }
    
    func listenKeyboard() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: NSNotification.Name.UIKeyboardWillShow, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: NSNotification.Name.UIKeyboardWillHide, object: nil)
    }
    
    @objc
    func keyboardWillShow(notification: NSNotification) {
        if inputEditor.isHidden == false, let keyboardSize = (notification.userInfo?[UIKeyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            keyboardHeight = keyboardSize.height
            inputEditor.frame.origin.y = view.frame.height - keyboardSize.height - inputEditor.frame.height
        }
    }
    
    @objc
    func keyboardWillHide(notification: NSNotification) {
        
    }
    
    @objc
    func handleMaskView() {
        inputEditorMaskView.isHidden = true
        inputEditor.textView.resignFirstResponder()
    }
    
    func displayEditor() {
        inputEditorMaskView.isHidden = false
        inputEditor.isHidden = false
        inputEditor.textView.becomeFirstResponder()
    }
    
    func inputHeightDidChange(_ height: CGFloat, _ line: Int) {
        UIView.animate(withDuration: 0.2) {
            self.inputEditor.frame = CGRect(x: 0, y: self.view.frame.height - self.keyboardHeight - height, width: self.inputEditor.frame.width, height: height)
        }
    }
    
    func inputDidSend(_ text: String) {
        
    }
}
