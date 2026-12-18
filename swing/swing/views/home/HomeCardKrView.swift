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
    var headerView: UIVisualEffectView!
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
        
        headerView = UIVisualEffectView(effect: nil)
        if #available(iOS 26.0, *) {
            headerView.cornerConfiguration = .corners(radius: .fixed(14))
        } else {
            headerView.layer.cornerRadius = 14
            headerView.clipsToBounds = true
        }
        contentView.addSubview(headerView)
        headerView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.trailing.lessThanOrEqualToSuperview().inset(16)
        }
        
        titleLabel = UILabel()
        headerView.contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(14)
            make.trailing.lessThanOrEqualToSuperview().inset(14)
            make.top.equalToSuperview().inset(10)
        }
        titleLabel.font = Theme.font.text.withSize(16)
        titleLabel.textColor = Theme.textColor.b1
        
        descriptionLabel = UILabel()
        headerView.contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel)
            make.trailing.lessThanOrEqualToSuperview().inset(14)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
            make.bottom.equalToSuperview().inset(10)
        }
        descriptionLabel.font = Theme.font.text.withSize(12)
    }
    
    func render() {
        let hasImage: Bool
        if !dataSource.image.isEmpty, let url = URL(string: dataSource.image) {
            hasImage = true
            backgroundImageView.isHidden = false
            backgroundImageView.sd_setImage(with: url, completed: nil)
            if #available(iOS 26.0, *) {
                headerView.effect = UIGlassEffect(style: .regular)
            } else {
                headerView.effect = UIBlurEffect(style: .systemThinMaterial)
            }
        } else {
            hasImage = false
            backgroundImageView.sd_cancelCurrentImageLoad()
            backgroundImageView.image = nil
            backgroundImageView.isHidden = true
            headerView.effect = nil
        }
        
        titleLabel.text = dataSource.title
        titleLabel.textColor = hasImage ? Theme.textColor.b1 : Theme.textColor.b2
        descriptionLabel.text = dataSource.description
        descriptionLabel.textColor = Theme.textColor.b2
        
        contentLabels.forEach { $0.removeFromSuperview() }
        contentLabels.removeAll()
        authorLabel?.removeFromSuperview()
        authorLineLabel?.removeFromSuperview()
        
        let contentOnLeft = hasImage && dataSource.side == .left
        let authorOnLeft = !hasImage || dataSource.side == .left
        let textColor = Theme.color.parseHexColor(dataSource.color.text) ?? Theme.textColor.b1
        // Preserve traditional right-to-left vertical reading order when anchoring from the leading edge.
        let orderedContent = contentOnLeft ? Array(dataSource.content.reversed()) : dataSource.content
        
        for c in orderedContent {
            let label = UILabel()
            addSubview(label)
            label.snp.makeConstraints { (make) in
                make.top.equalTo(headerView.snp.bottom).offset(28)
                if contentOnLeft {
                    if let last = contentLabels.last {
                        make.leading.equalTo(last.snp.trailing).offset(16)
                    } else {
                        make.leading.equalToSuperview().inset(36)
                    }
                } else {
                    if let last = contentLabels.last {
                        make.trailing.equalTo(last.snp.leading).offset(-16)
                    } else {
                        make.trailing.equalToSuperview().inset(36)
                    }
                }
            }
            
            label.font = Theme.font.kr.withSize(28)
            label.textColor = textColor
            label.numberOfLines = 0
            label.text = c.map { "\($0)\n" }.joined()
            contentLabels.append(label)
        }
        
        authorLabel = UILabel()
        addSubview(authorLabel)
        authorLabel.snp.makeConstraints { (make) in
            if authorOnLeft {
                make.leading.equalToSuperview().inset(36)
            } else {
                make.trailing.equalToSuperview().inset(36)
            }
            make.bottom.equalToSuperview().inset(28)
        }
        authorLabel.font = Theme.font.kr.withSize(20)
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
