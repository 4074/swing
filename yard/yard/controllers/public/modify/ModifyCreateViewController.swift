//
//  ModifyCreateViewController.swift
//  yard
//
//  Created by wen on 2018/12/26.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class ModifyCreateViewController: FeedbackViewController {

    var poetry: WikiPoetrySummaryItem!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func initView() {
        super.initView()
        
        navigationBar.topItem?.title = "添加勘误"
    }
    
    override func send() {
        if sending {
            return
        }
        sending = true
        
        if let user = AuthServive.user, let content = contentTextView.text, !content.isEmpty {
            view.showLoadingView()
            WikiService.createModify(uid: user.id, pid: poetry.id, content: content).map{ result -> Void in
                    self.close()
                }.catch{err in
                    self.renderErrorView()
                }.finally {
                    self.sending = false
                    self.view.hideLoadingView()
            }
        }
    }
}
