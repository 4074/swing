//
//  DateEditViewController.swift
//  yard
//
//  Created by wen on 2018/9/20.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class DateEditViewController: BaseViewController {

    var date: Date?
    var datePicker: UIDatePicker!
    var doneButton: UIBarButtonItem!
    var errorMessage: String = "保存失败"
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var didChange: ((Date) -> Promise<Any>)?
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
        
        datePicker = UIDatePicker()
        view.addSubview(datePicker)
        datePicker.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(12)
            make.height.equalTo(280)
        }
        datePicker.backgroundColor = Theme.color.white
        datePicker.maximumDate = Date()
        datePicker.locale = Locale(identifier: "zh_CN")
        datePicker.datePickerMode = .date
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(datePicker)
        }
    }
    
    @objc
    func handleDoneButton() {
        didChange?(datePicker.date).then{ _ -> Void in
            self.navigationController?.popViewController(animated: true)
            }.catch{ error in
                self.displayToast(message: self.errorMessage)
        }
    }
}
