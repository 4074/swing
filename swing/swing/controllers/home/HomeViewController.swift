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
            loadData(before: dataSource.first?.publishAt)
        }
    }
    
    func scrollToLeft(force: Bool = false) {
        scrollView.setContentOffset(.zero, animated: true)
        refreshIfNeed(force: force)
    }
    
    func loadData(before: Int64? = nil, after: Int64? = nil) {
        if before == nil && after == nil {
            view.showLoadingView()
        }
        HomeServive.loadList(before: before, after: after).map{ result -> Void in
            self.refreshDate = Date()
            if after != nil {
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
            } else if before != nil {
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
                if before == nil && after == nil {
                    self.view.hideLoadingView()
                }
        }
    }
    
    func renderCardView(cards: [Any], direction: NSTextAlignment) {
        let wasEmpty = cardViews.isEmpty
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
        
        updateBackgroundColorForScrollOffset(animated: wasEmpty || direction == .left)
    }
    
    override func renderTheme() {
        super.renderTheme()
        updateBackgroundColorForScrollOffset(animated: false)
        for v in cardViews {
            v.renderTheme()
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if #available(iOS 13.0, *), traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            updateBackgroundColorForScrollOffset(animated: false)
        }
    }
    
    private var pageWidth: CGFloat {
        return cardWidth + cardSpace
    }
    
    private func darkModeColor(from lightColor: UIColor) -> UIColor {
        var h: CGFloat = 0
        var s: CGFloat = 0
        var v: CGFloat = 0
        var a: CGFloat = 1
        guard lightColor.getHue(&h, saturation: &s, brightness: &v, alpha: &a) else {
            return Theme.color.background
        }
        // Convert HSB -> HSL so pastel light colors preserve their true saturation when darkened
        // (e.g. #F9DCD7 -> #7F291A), then convert back to HSB.
        let l = v * (1.0 - s / 2.0)
        let sHSL: CGFloat = (l == 0 || l == 1) ? 0 : (v - l) / min(l, 1.0 - l)
        let darkL = min(l, max(0.18, min(0.32, l * 0.33)))
        let darkSHSL = sHSL * 0.90
        let darkV = darkL + darkSHSL * min(darkL, 1.0 - darkL)
        let darkS: CGFloat = darkV == 0 ? 0 : 2.0 * (1.0 - darkL / darkV)
        return UIColor(hue: h, saturation: darkS, brightness: darkV, alpha: a)
    }
    
    private func adaptiveBackgroundColor(from lightColor: UIColor) -> UIColor {
        let darkColor = darkModeColor(from: lightColor)
        if #available(iOS 13.0, *) {
            return UIColor { traitCollection in
                traitCollection.userInterfaceStyle == .dark ? darkColor : lightColor
            }
        }
        return lightColor
    }
    
    private func backgroundColor(forCardAt index: Int) -> UIColor {
        guard index >= 0 && index < dataSource.count else {
            return Theme.color.background
        }
        if let kr = dataSource[index] as? HomeKr, let customColor = Theme.color.parseHexColor(kr.color.background) {
            return adaptiveBackgroundColor(from: customColor)
        }
        return Theme.color.background
    }
    
    private func rgbaComponents(of color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        let resolved: UIColor
        if #available(iOS 13.0, *) {
            resolved = color.resolvedColor(with: traitCollection)
        } else {
            resolved = color
        }
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 1
        if resolved.getRed(&r, green: &g, blue: &b, alpha: &a) {
            return (r, g, b, a)
        }
        var w: CGFloat = 0
        if resolved.getWhite(&w, alpha: &a) {
            return (w, w, w, a)
        }
        return (0, 0, 0, 1)
    }
    
    private func interpolatedColor(from: UIColor, to: UIColor, progress: CGFloat) -> UIColor {
        let t = max(0, min(1, progress))
        if t <= 0 { return from }
        if t >= 1 { return to }
        
        let c1 = rgbaComponents(of: from)
        let c2 = rgbaComponents(of: to)
        return UIColor(
            red: c1.r + (c2.r - c1.r) * t,
            green: c1.g + (c2.g - c1.g) * t,
            blue: c1.b + (c2.b - c1.b) * t,
            alpha: c1.a + (c2.a - c1.a) * t
        )
    }
    
    private func updateBackgroundColorForScrollOffset(animated: Bool = false) {
        let targetColor: UIColor
        if dataSource.isEmpty || pageWidth <= 0 || scrollView == nil {
            targetColor = Theme.color.background
        } else {
            let rawPage = scrollView.contentOffset.x / pageWidth
            let clampedPage = max(0, min(CGFloat(dataSource.count), rawPage))
            let lowerIndex = Int(floor(clampedPage))
            let upperIndex = min(lowerIndex + 1, dataSource.count)
            let progress = clampedPage - CGFloat(lowerIndex)
            let fromColor = backgroundColor(forCardAt: lowerIndex)
            let toColor = backgroundColor(forCardAt: upperIndex)
            targetColor = interpolatedColor(from: fromColor, to: toColor, progress: progress)
        }
        
        if animated {
            UIView.animate(withDuration: 0.35, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
                self.view.backgroundColor = targetColor
            }
        } else {
            view.backgroundColor = targetColor
        }
    }
}

extension HomeViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateBackgroundColorForScrollOffset(animated: false)
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if hasMore && scrollView.contentOffset.x == (view.frame.width - cardInset * 2 - cardSpace) * CGFloat(cardViews.count) {
            loadingView?.contentView.showLoadingView()
            if let last = dataSource.last {
                loadData(before: nil, after: last.publishAt)
            }
        } else {
            if let l = loadingView?.contentView.loadingView, !l.isHidden {
                loadingView?.contentView.hideLoadingView()
            }
        }
    }
    
}


