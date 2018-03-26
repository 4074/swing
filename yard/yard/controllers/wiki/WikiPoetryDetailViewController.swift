//
//  WikiPoetryDetailViewController.swift
//  yard
//
//  Created by wen on 2018/3/21.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiPoetryDetailViewController: UIViewController {

    var navigationBar: UINavigationBar!
    var scrollView: UIScrollView!
    var contentView: UIView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var poetry: WikiPoemSummaryItem!
    var dataSource: WikiPoetry!
    
    var poetryContentView: WikiPoetryContentView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        loadData()
    }

    func initView() {
        view.backgroundColor = Theme.color.white
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        _ = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        
        scrollView = UIScrollView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height - Consts.height.navigationBar))
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerX.equalTo(scrollView)
            make.height.equalTo(scrollView.frame.height + 1)
        }
        
        spinView = Shaper.createSpinView(view: scrollView)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(scrollView)
        }
    }
    
    func loadData() {
        scrollView.toggleSpinView(spinView, visible: true)
        WikiService.loadPoetryDetail(poetry).then{ result -> Void in
            self.dataSource = result
            self.renderView()
        }.always {
            self.scrollView.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView() {
        poetryContentView = WikiPoetryContentView(poetry: dataSource.content)
        contentView.addSubview(poetryContentView)
        poetryContentView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(poetryContentView.frame.width)
            make.height.equalTo(poetryContentView.frame.height)
        }
        
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(max(scrollView.frame.height + 1, poetryContentView.frame.height))
        }
    }
    
    @objc func goBack() {
        navigationController?.popViewController(animated: true)
    }

}
