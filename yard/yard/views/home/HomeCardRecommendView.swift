//
//  HomeCardRecommendView.swift
//  yard
//
//  Created by wen on 2018/7/29.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeCardRecommendView: HomeCardView {

    var imageView: UIImageView!
    var infoView: UIView!
    var poetrtLabel: UILabel!
    var authorLabel: UILabel!
    
    var dataSource: HomeRecommendData! {
        didSet {
            renderView()
        }
    }
    
    override func initView() {
        super.initView()
        
        infoView = UIView()
        contentView.addSubview(infoView)
        infoView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(100)
        }
        
        imageView = UIImageView()
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalTo(infoView.snp.top)
        }
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        
        poetrtLabel = UILabel()
        infoView.addSubview(poetrtLabel)
        poetrtLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-8)
        }
        poetrtLabel.font = Theme.font.poem.withSize(17)
        
        authorLabel = UILabel()
        infoView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
        }
        authorLabel.font = Theme.font.text.withSize(12)
        authorLabel.textAlignment = .right
        authorLabel.textColor = Theme.textColor.gray
    }
    
    func renderView() {
        imageView.image = UIImage(named: dataSource.image)
        poetrtLabel.text = dataSource.content
        authorLabel.text = "——\(dataSource.author)"
    }
}
