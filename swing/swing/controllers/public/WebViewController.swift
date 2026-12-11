//
//  WebViewController.swift
//  yard
//
//  Created by wen on 2019/2/8.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit
import WebKit

class WebViewController: BaseViewController {

    var url: String = ""
    var webView: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadData()
    }

    func initView() {
        initNavigationBar()
        
        webView = WKWebView()
        view.addSubview(webView)
        webView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        webView.navigationDelegate = self
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        view.addErrorView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
    }
    
    func loadData() {
        if let u = URL(string: url) {
            view.showLoadingView()
            webView.load(URLRequest(url: u))
        }
    }
}

extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        view.hideLoadingView()
        navigationBar.topItem?.title = webView.title
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        view.hideLoadingView()
        view.showErrorView(error: error, retry: {
            self.loadData()
        })
    }
}
