//
//  HomeViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeViewController: UIViewController {

    var navigationBar: DefaultNavigationBar!
    var scrollView: UIScrollView!
    var contentView: UIView!
    var cardViews = [HomeCardView]()
    var dataSource: [String] = ["", "", "", "", ""]
    var cardWidth: CGFloat = 0
    var cardSpace: CGFloat = 16
    var cardInset: CGFloat = 20
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        cardWidth = DeviceInfo.resolution.width - (cardSpace + cardInset) * 2
        
        initView()
        renderCardView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    func initView() {
        view.backgroundColor = Theme.color.grayBackground
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "今日")
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        
        scrollView = UIScrollView()
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.width.equalTo(cardWidth + cardSpace)
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        scrollView.isPagingEnabled = true
        scrollView.clipsToBounds = false
        scrollView.showsHorizontalScrollIndicator = false
        view.addGestureRecognizer(scrollView.panGestureRecognizer)
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerY.equalTo(scrollView)
            make.width.equalTo(CGFloat(dataSource.count) * (cardWidth + cardSpace))
        }
    }
    
    func renderCardView() {
        for (index, _) in dataSource.enumerated() {
            let card = HomeCardView()
            card.tag = index
            
            contentView.addSubview(card)
            card.snp.makeConstraints({ (make) in
                if let last = cardViews.last {
                    make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                } else {
                    make.leading.equalToSuperview().inset(cardSpace + cardInset)
                }
                make.top.equalToSuperview()
                make.bottom.equalToSuperview().inset(cardSpace)
                make.width.equalTo(cardWidth)
            })
            
            cardViews.append(card)
        }
    }
}




