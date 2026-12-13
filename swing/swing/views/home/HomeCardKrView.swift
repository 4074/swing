//
//  HomeCardKrView.swift
//  yard
//
//  Created by wen on 2018/12/10.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import SDWebImage

class HomeCardKrView: HomeCardView {
    
    var backgroundImageView: UIImageView!
    var headerView: UIView!
    var shadowLayer: CALayer!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var contentLabels: [UILabel] = []
    var authorLabel: UILabel!
    var authorLineLabel: UILabel!
    var dataSource: HomeKr! {
        didSet {
            render()
        }
    }
    
    var colors: [String: (head: String, background: String, text: String, description: String)] = [
        "blue": ("#daf7f4", "#f1fcfb", "#05334c", "#70939d"),
        "yellow": ("#f9e6bd", "#fcf5e5", "#451312", "#98704b"),
        "green": ("#c7f2d0", "#e9f9ef", "#433c18", "#6c8c33")
    ]
    
    override func initView() {
        super.initView()
        
        contentView.backgroundColor = Theme.color.content
        backgroundImageView = UIImageView(frame: bounds)
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.isHidden = true
        contentView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        headerView = UIView(frame: CGRect(x: 0, y: 0, width: 600, height: 64))
        contentView.addSubview(headerView)
        headerView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(64)
        }
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.top.equalToSuperview().inset(16)
        }
        titleLabel.font = Theme.font.text.withSize(16)
        titleLabel.textColor = Theme.textColor.b1
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
    }
    
    func render() {
        if !dataSource.image.isEmpty, let url = URL(string: dataSource.image) {
            backgroundImageView.isHidden = false
            backgroundImageView.sd_setImage(with: url, completed: nil)
        } else {
            backgroundImageView.sd_cancelCurrentImageLoad()
            backgroundImageView.image = nil
            backgroundImageView.isHidden = true
        }
        
        titleLabel.text = dataSource.title
        titleLabel.textColor = Theme.textColor.b2
        descriptionLabel.text = dataSource.description
        descriptionLabel.textColor =  Theme.textColor.b2
        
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
            label.textColor = Theme.textColor.b1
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
        authorLabel.textColor = Theme.textColor.b1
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
            id: dataSource.pid,
            title: "",
            description: "",
            author: "",
            dynasty: ""
        )
        next.poetry = poetry
        controller?.navigationController?.pushViewController(next, animated: true)
    }
}
