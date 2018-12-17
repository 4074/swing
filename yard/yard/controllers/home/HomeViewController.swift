//
//  HomeViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeViewController: BaseViewController, UIGestureRecognizerDelegate {

    var scrollView: UIScrollView!
    var contentView: UIView!
    var cardViews = [HomeCardView]()
    var dataSource: [Any] = []
    var cardWidth: CGFloat = 0
    var cardSpace: CGFloat = 16
    var cardInset: CGFloat = 20
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        _ = Utils.setTimeout(1) {
            self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        }
        
        cardWidth = DeviceInfo.resolution.width - (cardSpace + cardInset) * 2
        
        initView()
        loadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
        view.backgroundColor = Theme.color.grayBackground
        initNavigationBar(title: "今日", withBack: false)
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
    
    func loadData() {
        HomeServive.loadList().then{ result -> Void in
            self.dataSource = result
            self.renderCardView()
        }
    }
    
    func renderCardView() {
        let cardFrame = CGRect(x: 0, y: 0, width: cardWidth, height: view.frame.height - cardInset * 2 - Consts.height.navigationBar - Consts.height.tabBar)
        for (index, item) in dataSource.enumerated() {
            var card: HomeCardView?
            if let recommend = item as? HomeRecommendData {
                let c = HomeCardRecommendView()
                c.dataSource = recommend
                card = c
            } else if let rank = item as? HomeReadRank {
                let c = HomeCardReadRankView()
                c.dataSource = rank
                c.controller = self
                card = c
            } else if let kr = item as? HomeKr {
                let c = HomeCardKrView()
                c.dataSource = kr
                c.controller = self
                card = c
            } else if let hotPost = item as? HomeHotPost {
                let c = HomeCardHotPostView(frame: cardFrame)
                c.dataSource = hotPost
                c.controller = self
                card = c
            }
            
            if let card = card {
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
        
        contentView.snp.updateConstraints { (make) in
            make.width.equalTo(CGFloat(dataSource.count) * (cardWidth + cardSpace))
        }
    }
}




