//
//  TextEditViewController.swift
//  yard
//
//  Created by wen on 2018/9/20.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class TextEditViewController: BaseViewController {
    
    var text: String = ""
    var placeholder: String = ""
    var tips: String = ""
    var errorMessage = "保存失败"
    
    var doneButton: UIBarButtonItem!
    var textWrapView: UIView!
    var textField: UITextField!
    var tipsLabel: UILabel!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var didChange: ((String) -> Promise<Any>)?
    var editable: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
    }
    
    func initView() {
        initNavigationBar()
        
        doneButton = UIBarButtonItem(title: "保存", style: .plain, target: self, action: #selector(self.handleDoneButton))
        navigationBar.topItem?.rightBarButtonItem = doneButton
        
        view.backgroundColor = Theme.color.grayBackground
        textWrapView = UIView()
        view.addSubview(textWrapView)
        textWrapView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.height.equalTo(44)
        }
        textWrapView.backgroundColor = Theme.color.white
        
        textField = UITextField()
        textWrapView.addSubview(textField)
        textField.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.height.equalTo(24)
        }
        textField.font = Theme.font.text.withSize(16)
        textField.textColor = Theme.textColor.black
        textField.placeholder = placeholder
        textField.text = text
        
        tipsLabel = UILabel()
        view.addSubview(tipsLabel)
        tipsLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(textField)
            make.top.equalTo(textWrapView.snp.bottom).offset(8)
        }
        tipsLabel.font = Theme.font.text.withSize(12)
        tipsLabel.textColor = Theme.textColor.gray
        tipsLabel.text = tips
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(textWrapView)
        }
    }
    
    @objc
    func handleDoneButton() {
        didChange?(textField.text ?? "").then{ _ -> Void in
            self.navigationController?.popViewController(animated: true)
        }.catch{ error in
            self.displayToast(message: self.errorMessage)
        }
    }
}
