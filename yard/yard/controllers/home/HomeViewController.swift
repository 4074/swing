//
//  HomeViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import ZLSwipeableViewSwift

class HomeViewController: UIViewController {

    var navigationBar: DefaultNavigationBar!
    var swipeableView: ZLSwipeableView!
    var cardCount = 5
    var cardIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        swipeableView.nextView = {
            return self.nextCardView()
        }
    }
    
    func initView() {
        view.backgroundColor = Theme.color.grayBackground
        navigationBar = Shaper.addDefaultNavigationBar(view: view)
        
        let swipeableViewFrame = CGRect(x: 0, y: 0, width: view.bounds.width - 64, height: view.bounds.height - 120 - Consts.height.navigationBar - Consts.height.tabBar)
        swipeableView = ZLSwipeableView(frame: swipeableViewFrame)
        view.addSubview(swipeableView)
        swipeableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(32)
            make.trailing.equalToSuperview().inset(32)
            make.top.equalTo(navigationBar.snp.bottom).offset(60)
            make.height.equalTo(swipeableViewFrame.height)
        }
    }
    
    func nextCardView() -> UIView? {
        if cardIndex >= cardCount {
//            return nil
        }
        
        let card = HomeCardView(frame: swipeableView.bounds)
        let poem = HomePoem(title: "", soul: ["座中泣下谁最多", "江州司马青衫湿"], author: "白居易")
        card.dataSource = poem
        card.backgroundColor = Theme.color.white
        card.layer.addBorder(Theme.color.grayBorder)
        card.layer.shadowColor = Theme.color.darkBorder.cgColor
        card.layer.shadowRadius = 4
        card.tag = cardIndex
        
        cardIndex += 1
        
        return card
    }
}
