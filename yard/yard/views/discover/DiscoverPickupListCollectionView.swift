//
//  DiscoverPickupListCollectionView.swift
//  yard
//
//  Created by wen on 2018/4/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupListCollectionView: UICollectionView {
    
    var data = [PickupMatch]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didChange: ((_ match: PickupMatch) -> Void)?
    
    var selectEnabled = true
    
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    init(frame: CGRect) {
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = 8
        let cellWidth: CGFloat = (frame.width - (cols - 1) * 8 - 32) / cols
        
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: cellWidth)
        collectionViewLayout.minimumLineSpacing = 8
        collectionViewLayout.minimumInteritemSpacing = 8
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
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let match = data[indexPath.row]
        
        if let did = didChange, match.got || isActive(index: indexPath.row) {
            did(match)
        }
    }
}

class DiscoverPickupListCollectionViewCell: UICollectionViewCell {
    
    var titleLabel: UILabel!
    var checkLabel: UILabel!
    var lockLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        
        contentView.layer.cornerRadius = 4
        contentView.layer.masksToBounds = true
        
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
        checkLabel.setFont(UIFont.ionicon(of: 12))
        checkLabel.textColor = Theme.color.tint
        checkLabel.text = String.ionicon(with: .mdCheckmark)
        
        lockLabel = UILabel()
        contentView.addSubview(lockLabel)
        lockLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        lockLabel.setFont(UIFont.ionicon(of: 20))
        lockLabel.textColor = Theme.textColor.gray
        lockLabel.textAlignment = .center
        lockLabel.text = String.ionicon(with: .iosLock)
        lockLabel.backgroundColor = Theme.color.grayBackground.withAlphaComponent(0.4)
    }
    
    func renderView(match: PickupMatch, active: Bool) {
        titleLabel.text = String(match.index)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.backgroundColor = Theme.color.grayBackground
        titleLabel.setFont(Theme.font.text.withSize(14))
        checkLabel.isHidden = true
        lockLabel.isHidden = true
        
        if active {
            titleLabel.textColor = Theme.color.white
            titleLabel.backgroundColor = Theme.color.pickup.cyan.withAlphaComponent(0.8)
            titleLabel.setFont(UIFont.systemFont(ofSize: 16, weight: .bold))
        } else if match.got {
//            checkLabel.isHidden = false
            titleLabel.setFont(UIFont.ionicon(of: 14))
            titleLabel.text = String.ionicon(with: .mdCheckmark)
            titleLabel.textColor = Theme.color.pickup.cyan
            titleLabel.backgroundColor = Theme.color.pickup.cyanLight.withAlphaComponent(0.2)
        } else {
//            titleLabel.textColor = Theme.color.white
            titleLabel.text = ""
            titleLabel.backgroundColor = Theme.textColor.black.withAlphaComponent(0.2)
            lockLabel.isHidden = false
        }
    }
    
}


