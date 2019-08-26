//
//  DiscoverPickupListCollectionView.swift
//  yard
//
//  Created by wen on 2018/4/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupListCollectionView: UICollectionView {
    
    var lastGot: Int = 0
    var data = [PickupMatch]() {
        didSet {
            lastGot = 0
            for item in data {
                if !item.got {
                    lastGot = (item.index - 1)
                    break
                }
            }
            self.reloadData()
        }
    }
    
    var didChange: ((_ match: PickupMatch?) -> Void)?
    var textColor: UIColor = DiscoverPickupListViewController.textColor
    
    var selectEnabled = true
    
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    init(frame: CGRect) {
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = 7
        let cellWidth: CGFloat = (frame.width - (cols - 1) * 12 - 32) / cols
        
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: cellWidth)
        collectionViewLayout.minimumLineSpacing = 12
        collectionViewLayout.minimumInteritemSpacing = 12
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        super.init(frame: frame, collectionViewLayout: collectionViewLayout)
        initView()
    }
    
    func initView() {
        self.dataSource = self
        self.delegate = self
        self.backgroundColor = .clear
        self.register(DiscoverPickupListCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
    }
    
    func isActive(index: Int) -> Bool {
        if !data[index].got && (index == 0 || data[index - 1].got) {
            return true
        }
        return false
    }
}

extension DiscoverPickupListCollectionView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! DiscoverPickupListCollectionViewCell
        let match = data[indexPath.row]
        
        cell.renderView(match: match, active: isActive(index: indexPath.row))
        let diff = Float(match.index - lastGot)
        let opacity = diff <= 0 ? 1 : (diff >= 16 ? 0 : (diff <= 4 ? 1 : (1 - ((diff - 4) / 12))))
        cell.contentView.layer.opacity = opacity
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let match = data[indexPath.row]
        
        if let did = didChange {
            did(match.got || isActive(index: indexPath.row) ? match : nil)
        }
    }
}

class DiscoverPickupListCollectionViewCell: UICollectionViewCell {
    
    var titleLabel: UILabel!
    var checkLabel: UILabel!
    var lockLabel: UILabel!
    var textColor = DiscoverPickupListViewController.textColor
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        
//        contentView.layer.cornerRadius = 4
//        contentView.layer.masksToBounds = true
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        titleLabel.setFont(Theme.font.text.withSize(14))
        titleLabel.textAlignment = .center
        
        checkLabel = UILabel()
        contentView.addSubview(checkLabel)
        checkLabel.snp.makeConstraints { (make) in
            make.right.equalToSuperview().inset(2)
            make.top.equalToSuperview().inset(1)
        }
        checkLabel.setFont(UIFont.ionicon(of: 16))
        checkLabel.textColor = Theme.color.tint
        checkLabel.text = String.ionicon(with: .mdCheckmarkCircle)
        
        lockLabel = UILabel()
        contentView.addSubview(lockLabel)
        lockLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        lockLabel.setFont(UIFont.ionicon(of: 20))
        lockLabel.textColor = textColor.withAlphaComponent(0.8) //Theme.textColor.w1.withAlphaComponent(0.2)
        lockLabel.textAlignment = .center
        lockLabel.text = String.ionicon(with: .iosLock)
    }
    
    func renderView(match: PickupMatch, active: Bool) {
        titleLabel.text = String(match.index)
        titleLabel.textColor = textColor
        titleLabel.backgroundColor = Theme.color.background
        titleLabel.setFont(Theme.font.text.withSize(14))
        checkLabel.isHidden = true
        lockLabel.isHidden = true
        
        if active {
            titleLabel.textColor = textColor
            titleLabel.backgroundColor = Theme.color.black.withAlphaComponent(0.1)
            titleLabel.setFont(Theme.font.text.withSize(18))
        } else if match.got {
            titleLabel.setFont(UIFont.ionicon(of: 28))
            titleLabel.text = String.ionicon(with: .iosCheckmarkCircleOutline)
            titleLabel.textColor = textColor
            titleLabel.backgroundColor = Theme.color.black.withAlphaComponent(0.1)
        } else {
            titleLabel.text = ""
            titleLabel.backgroundColor = Theme.color.black.withAlphaComponent(0.6)
            lockLabel.isHidden = false
        }
    }
    
}


