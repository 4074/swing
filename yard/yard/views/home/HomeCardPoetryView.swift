//
//  HomeCardView.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class HomeCardPoetryView: UIView {

    var soulLabels = [UILabel]()
    var authorLabel: UILabel!
    var sealLabel: SealLabel!
    var dataSource: HomePoem! {
        didSet {
            renderView()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func renderView() {
        for soul in dataSource.soul {
            let label = UILabel()
            self.addSubview(label)
            label.snp.makeConstraints({ (make) in
                if let last = soulLabels.last {
                    make.trailing.equalTo(last.snp.leading).offset(-8)
                } else {
                    make.trailing.equalToSuperview().inset(24)
                }
                make.top.equalToSuperview().inset(32)
                make.width.equalTo(32)
            })
            label.font = Theme.font.poem.withSize(28)
            label.textColor = Theme.textColor.black
            label.numberOfLines = 0
            label.text = soul.components(separatedBy: "").joined(separator: "\n")
            
            soulLabels.append(label)
        }
        
        sealLabel = SealLabel()
        self.addSubview(sealLabel)
        sealLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(24)
            make.width.equalTo(sealLabel.frame.width)
            make.height.equalTo(sealLabel.frame.height)
        }
        
        authorLabel = UILabel()
        self.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.centerX.equalTo(sealLabel)
            make.width.equalTo(sealLabel)
            make.bottom.equalTo(sealLabel.snp.top).offset(-8)
        }
        authorLabel.font = Theme.font.poem.withSize(20)
        authorLabel.textAlignment = .center
        authorLabel.textColor = Theme.textColor.black
        authorLabel.numberOfLines = 0
        authorLabel.text = dataSource.author.components(separatedBy: "").joined(separator: "\n")
    }
}
