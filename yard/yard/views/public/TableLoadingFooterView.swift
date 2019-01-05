//
//  TableLoadingFooterView.swift
//  yard
//
//  Created by wen on 2018/8/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class TableLoadingFooterView: UIView {
    
    var aiView: UIActivityIndicatorView!
    var tipsLabel: UILabel!
    var status: LoadingStatus = .normal
    
    var texts: [LoadingStatus: String] = [
        .loading: "",
        .normal: "",
        .noMore: "没有更多了啦～",
        .hidden: ""
    ]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    enum LoadingStatus {
        case normal
        case loading
        case noMore
        case hidden
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.backgroundColor = Theme.color.white
        
        aiView = UIActivityIndicatorView()
        self.addSubview(aiView)
        aiView.snp.makeConstraints { make -> Void in
            make.center.equalToSuperview()
            make.height.equalTo(40)
        }
        aiView.color = Theme.color.loading
        
        tipsLabel = UILabel()
        self.addSubview(tipsLabel)
        tipsLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        tipsLabel.font = UIFont.systemFont(ofSize: 12)
        tipsLabel.textColor = Theme.textColor.gray
        
        setStatus(.hidden)
    }
    
    func setStatus(_ status: LoadingStatus) {
        self.status = status
        
        self.isHidden = false
        tipsLabel.text = texts[status]
        
        switch status {
        case .normal, .noMore:
            aiView.isHidden = true
            aiView.stopAnimating()
            tipsLabel.isHidden = false
        case .loading:
            tipsLabel.isHidden = true
            aiView.isHidden = false
            aiView.startAnimating()
        case .hidden:
            self.isHidden = true
        }
    }
}
