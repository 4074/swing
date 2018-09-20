//
//  MineEditUsernameViewController.swift
//  yard
//
//  Created by wen on 2018/9/16.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class MineEditUsernameViewController: TextEditViewController {

    var user: User!
    var didUserChange: ((User) -> Void)?
    
    override func viewDidLoad() {
        text = user.username
        placeholder = "输入昵称"
        tips = "4-14个字符，30天内限修改一次"
        
        super.viewDidLoad()
        loadEditable()
    }
    
    func loadEditable() {
        MineService.loadUsernameEditable(id: user.id).then{ result -> Void in
            self.editable = result.editable
            if !result.editable {
                let attributedText = NSMutableAttributedString(string: self.tips + "，" + result.message, attributes: [:])
                attributedText.addAttributes([NSAttributedStringKey.foregroundColor: Theme.textColor.red], range: NSRange(location: self.tips.count + 1, length: result.message.count))
                self.tipsLabel.attributedText = attributedText
                
                self.doneButton.isEnabled = false
                self.textField.isEnabled = false
            }
        }
    }

    @objc
    override func handleDoneButton() {
        if let t = textField.text, editable {
            saveUser(key: "username", value: t)
        }
    }
    
    func saveUser(key: String, value: String) {
        view.toggleSpinView(spinView, visible: true)
        MineService.saveUserInfo(id: user.id, key: key, value: value).then{ result -> Void in
            self.didUserChange?(result)
            self.navigationController?.popViewController(animated: true)
            }.catch{ error in
                self.displayToast(message: error.localizedDescription)
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
}
