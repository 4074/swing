//
//  DiscoverApplicationCollectionView.swift
//  yard
//
//  Created by wen on 2018/3/27.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverApplicationCollectionView: UICollectionView {

    var data: [DiscoverApplication] = [] {
        didSet {
            reloadData()
        }
    }
    
    var didSelected: ((_ data: DiscoverApplication) -> Void)?
    
    init(frame: CGRect) {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 48, height: 48)
        layout.minimumInteritemSpacing = 16
        super.init(frame: frame, collectionViewLayout: layout)
        
        backgroundColor = .clear
        register(DiscoverApplicationCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        dataSource = self
        delegate = self
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension DiscoverApplicationCollectionView: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! DiscoverApplicationCollectionViewCell
        let item = data[indexPath.row]
        cell.render(data: item)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = data[indexPath.row]
        if let d = didSelected {
            d(item)
        }
    }
}

class DiscoverApplicationCollectionViewCell: UICollectionViewCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var tagButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        iconLabel = UILabel()
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(36)
            make.height.equalTo(36)
        }
        iconLabel.layer.cornerRadius = 18
        iconLabel.layer.masksToBounds = true
        iconLabel.font = UIFont.ionicon(of: 24)
        iconLabel.textColor = Theme.textColor.white
        iconLabel.textAlignment = .center
        
        tagButton = UIButton()
        contentView.addSubview(tagButton)
        tagButton.snp.makeConstraints { (make) in
            make.bottom.equalTo(iconLabel)
            make.leading.equalTo(iconLabel.snp.trailing).offset(-10)
            make.height.equalTo(16)
        }
        tagButton.titleLabel?.font = Theme.font.text.withSize(10)
        tagButton.backgroundColor = Theme.color.tint
        tagButton.layer.cornerRadius = 8
        tagButton.layer.borderWidth = 2
        tagButton.layer.borderColor = Theme.color.white.cgColor
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(iconLabel.snp.bottom).offset(8)
        }
        titleLabel.font = Theme.font.text.withSize(13)
        titleLabel.textColor = Theme.textColor.black
    }
    
    func render(data: DiscoverApplication) {
        titleLabel.text = data.name
        if data.tag.isEmpty {
            tagButton.isHidden = true
        } else {
            tagButton.isHidden = false
            tagButton.setTitle(" \(data.tag) ", for: .normal)
        }
        switch data.key {
        case "head":
            iconLabel.backgroundColor = Theme.color.weibo.orange
            iconLabel.text = String.ionicon(with: .iosFlame)
        case "pickup":
            iconLabel.backgroundColor = Theme.color.weibo.green
            iconLabel.text = String.ionicon(with: .iosGameControllerA)
        case "exam":
            iconLabel.backgroundColor = Theme.color.weibo.blue
            iconLabel.text = String.ionicon(with: .iosBarcode)
        default:
            break
        }
    }
}




