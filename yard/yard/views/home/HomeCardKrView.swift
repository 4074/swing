//
//  HomeCardKrView.swift
//  yard
//
//  Created by wen on 2018/12/10.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class HomeCardKrView: HomeCardView {
    
    var headerView: UIView!
    var shadowLayer: CALayer!
    var titleLabel: UILabel!
    var modeLabel: UILabel!
    var descriptionLabel: UILabel!
    var contentLabels: [UILabel] = []
    var authorLabel: UILabel!
    var authorLineLabel: UILabel!
    var dataSource: HomeKr! {
        didSet {
            render()
        }
    }
    var controller: UIViewController?
    
    var colors: [String: (head: String, background: String, text: String, description: String)] = [
        "blue": ("#daf7f4", "#f1fcfb", "#05334c", "#70939d"),
        "yellow": ("#f9e6bd", "#fcf5e5", "#451312", "#98704b"),
        "green": ("#c7f2d0", "#e9f9ef", "#433c18", "#6c8c33")
    ]
    
    override func initView() {
        super.initView()
        
        headerView = UIView(frame: CGRect(x: 0, y: 0, width: 600, height: 94))
        contentView.addSubview(headerView)
        headerView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(94)
        }
        
        shadowLayer = CALayer()
        shadowLayer.frame = CGRect(x: 0, y: -200, width: 600, height: 294)
        shadowLayer.backgroundColor = UIColor.white.cgColor
        shadowLayer.shadowColor = UIColor.black.cgColor
        shadowLayer.isHidden = true
//        shadowLayer.shadowRadius = 8
//        shadowLayer.shadowOpacity = 0.4
        headerView.layer.insertSublayer(shadowLayer, at: 0)
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.top.equalToSuperview().inset(24)
        }
        titleLabel.font = Theme.font.text.withSize(24)
        titleLabel.textColor = Theme.textColor.black
        
        modeLabel = UILabel()
        contentView.addSubview(modeLabel)
        modeLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel.snp.trailing).offset(42)
            make.centerY.equalTo(titleLabel)
        }
        modeLabel.font = Theme.font.xs.withSize(32)
        modeLabel.textColor = Theme.textColor.black
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
        descriptionLabel.textColor = Theme.textColor.lightGray
    }
    
    func render() {
        let color = colors[dataSource.mode == .m ? "blue" : "yellow"]!
        headerView.backgroundColor = UIColor.fromHexString(color.head)

        let textColor = UIColor.fromHexString(color.text)
        titleLabel.text = dataSource.title
        titleLabel.textColor = textColor
        descriptionLabel.text = dataSource.description
        descriptionLabel.textColor = UIColor.fromHexString(color.description)
        backgroundColor = UIColor.fromHexString(color.background)
        
        for c in dataSource.content {
            let label = UILabel()
            addSubview(label)
            label.snp.makeConstraints { (make) in
                make.top.equalTo(headerView.snp.bottom).offset(36)
                if let last = contentLabels.last {
                    make.trailing.equalTo(last.snp.leading).offset(-16)
                } else {
                    make.trailing.equalToSuperview().inset(36)
                }
            }
            
            label.font = Theme.font.poem.withSize(28)
            label.textColor = textColor
            label.numberOfLines = 0
            label.text = c.map { "\($0)\n" }.joined()
            contentLabels.append(label)
        }
        
        authorLabel = UILabel()
        addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(36)
            make.bottom.equalToSuperview().inset(28)
        }
        authorLabel.font = Theme.font.poem.withSize(20)
        authorLabel.textAlignment = .center
        authorLabel.textColor = textColor
        authorLabel.numberOfLines = 0
        authorLabel.text = dataSource.author.map { "\($0)\n" }.joined()
        
        authorLineLabel = UILabel()
        addSubview(authorLineLabel)
        authorLineLabel.snp.makeConstraints { (make) in
            make.bottom.equalTo(authorLabel.snp.top).offset(-12)
            make.centerX.equalTo(authorLabel)
        }
        authorLineLabel.font = authorLabel.font
        authorLineLabel.textAlignment = .center
        authorLineLabel.textColor = authorLabel.textColor.withAlphaComponent(0.6)
        authorLineLabel.numberOfLines = 0
        authorLineLabel.text = "|\n|"
    }
    
    override func handleSelect() {
        let next = WikiPoetryDetailViewController()
        let poetry = WikiPoetrySummaryItem(
            id: dataSource.id,
            title: "",
            description: "",
            author: "",
            dynasty: ""
        )
        next.poetry = poetry
        controller?.navigationController?.pushViewController(next, animated: true)
    }
}
