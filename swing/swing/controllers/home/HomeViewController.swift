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
    var loadingView: HomeCardLoadingView?
    var dataSource: [HomeCard] = []
    var cardWidth: CGFloat = 0
    var cardSpace: CGFloat = 16
    var cardInset: CGFloat = 20
    var hasMore: Bool = true
    
    var refreshDate: Date = Date()
    @objc var needRefresh: Bool {
        get {
            // 10分钟刷新
            return Date().timeIntervalSince(refreshDate) > 10 * 60
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        _ = Utils.setTimeout(1) {
            self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        }
        
        cardWidth = DeviceInfo.resolution.width - (cardSpace + cardInset) * 2
        
        NotificationCenter.default.addObserver(self, selector: #selector(didBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        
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
        view.backgroundColor = Theme.color.background
        initNavigationBar(title: "今日", withBack: false)
        Shaper.setNavigationBarClear(navigationBar)
        
        scrollView = UIScrollView()
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.width.equalTo(cardWidth + cardSpace)
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            if #available(iOS 26.0, *) {
                make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-8)
            } else {
                make.bottom.equalToSuperview()
            }
        }
        if #available(iOS 26.0, *) {
            scrollView.contentInsetAdjustmentBehavior = .never
        }
        scrollView.isPagingEnabled = true
        scrollView.clipsToBounds = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        view.addGestureRecognizer(scrollView.panGestureRecognizer)
        
        contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { (make) in
            make.edges.equalTo(scrollView)
            make.centerY.equalTo(scrollView)
            make.width.equalTo(CGFloat(dataSource.count) * (cardWidth + cardSpace))
        }
        
        let e = view.addErrorView()
        e.snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        e.backgroundColor = nil
        
        let l = view.addLoadingView()
        l.snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
        l.backgroundColor = nil
    }
    
    @objc
    func didBecomeActive() {
        refreshIfNeed()
    }
    
    func refreshIfNeed(force: Bool = false) {
        if needRefresh || force {
            loadData(beforeId: dataSource.first?.id)
        }
    }
    
    func scrollToLeft(force: Bool = false) {
        scrollView.setContentOffset(.zero, animated: true)
        refreshIfNeed(force: force)
    }
    
    func loadData(beforeId: Int? = nil, afterId: Int? = nil) {
        if beforeId == nil && afterId == nil {
            view.showLoadingView()
        }
        HomeServive.loadList(beforeId: beforeId, afterId: afterId).map{ result -> Void in
            self.refreshDate = Date()
            if afterId != nil {
                if !result.isEmpty {
                    var needAdd = [HomeCard]()
                    for item in result {
                        if self.dataSource.first(where: { (d) -> Bool in
                            d.id == item.id
                        }) == nil {
                            needAdd.append(item)
                        }
                    }
                    self.dataSource += needAdd
                    self.renderCardView(cards: needAdd, direction: .right)
                } else {
                    self.hasMore = false
                    self.loadingView?.contentView.showEmptyView(message: "没有更多了")
                }
            } else if beforeId != nil {
                if !result.isEmpty {
                    var needAdd = [HomeCard]()
                    for item in result {
                        if self.dataSource.first(where: { (d) -> Bool in
                            d.id == item.id
                        }) == nil {
                            needAdd.append(item)
                        }
                    }
                    self.dataSource = needAdd + self.dataSource
                    self.renderCardView(cards: needAdd, direction: .left)
                }
            } else {
                self.dataSource = result
                self.renderCardView(cards: result, direction: .right)
            }
            }.catch { error in
                self.view.showErrorView(error: error, retry: {
                    self.loadData()
                })
            }.finally {
                if beforeId == nil && afterId == nil {
                    self.view.hideLoadingView()
                }
        }
    }
    
    func renderCardView(cards: [Any], direction: NSTextAlignment) {
        let topHeight = navigationBar.frame.maxY > 0 ? navigationBar.frame.maxY : Consts.height.navigationBar
        let bottomHeight = max(Consts.height.tabBar, view.safeAreaInsets.bottom)
        let cardHeight = scrollView.frame.height > 0
            ? max(0, scrollView.frame.height - cardSpace)
            : (view.frame.height - cardInset * 2 - topHeight - bottomHeight)
        let cardFrame = CGRect(x: 0, y: 0, width: cardWidth, height: cardHeight)
        var currentCardView: [HomeCardView] = []
        
        for (index, item) in cards.enumerated() {
            var card: HomeCardView?
            if let rank = item as? HomeReadRank {
                let c = HomeCardReadRankView()
                c.dataSource = rank
                c.controller = self
                card = c
            } else if let kr = item as? HomeKr {
                let c = HomeCardKrView(frame: cardFrame)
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
                    if direction == .right {
                        if let last = cardViews.last {
                            make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                        } else {
                            make.leading.equalToSuperview().inset(cardSpace + cardInset)
                        }
                    } else if direction == .left {
                        if let last = currentCardView.last {
                            make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                        } else {
                            make.leading.equalToSuperview().inset(cardSpace + cardInset)
                        }
                    }
                    make.top.equalToSuperview()
                    make.bottom.equalToSuperview().inset(cardSpace)
                    make.width.equalTo(cardWidth)
                })
                
                if direction == .right {
                    cardViews.append(card)
                } else {
                    currentCardView.append(card)
                }
            }
        }
        
        if direction == .left, let first = cardViews.first, let last = currentCardView.last {
            first.snp.remakeConstraints({ (make) in
                make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                make.top.equalToSuperview()
                make.bottom.equalToSuperview().inset(cardSpace)
                make.width.equalTo(cardWidth)
            })
            cardViews = currentCardView + cardViews
        }
        
        if let last = cardViews.last {
            if let l = loadingView {
                l.snp.remakeConstraints { (make) in
                    make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                    make.top.equalToSuperview()
                    make.bottom.equalToSuperview().inset(cardSpace)
                    make.width.equalTo(cardWidth)
                }
            } else {
                loadingView = HomeCardLoadingView()
                contentView.addSubview(loadingView!)
                loadingView?.snp.makeConstraints { (make) in
                    make.leading.equalTo(last.snp.trailing).offset(cardSpace)
                    make.top.equalToSuperview()
                    make.bottom.equalToSuperview().inset(cardSpace)
                    make.width.equalTo(cardWidth)
                }
                
            }
        }
        
        contentView.snp.updateConstraints { (make) in
            make.width.equalTo(CGFloat(cardViews.count + 1) * (cardWidth + cardSpace))
        }
    }
    
    override func renderTheme() {
        super.renderTheme()
        for v in cardViews {
            v.renderTheme()
        }
    }
}

extension HomeViewController: UIScrollViewDelegate {
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if hasMore && scrollView.contentOffset.x == (view.frame.width - cardInset * 2 - cardSpace) * CGFloat(cardViews.count) {
            loadingView?.contentView.showLoadingView()
            if let last = dataSource.last {
                loadData(beforeId: nil, afterId: last.id)
            }
        } else {
            if let l = loadingView?.contentView.loadingView, !l.isHidden {
                loadingView?.contentView.hideLoadingView()
            }
        }
    }
    
}


