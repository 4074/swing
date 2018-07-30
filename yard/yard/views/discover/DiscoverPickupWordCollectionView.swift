//
//  DiscoverPickupWordCollectionView.swift
//  yard
//
//  Created by wen on 2018/4/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupWordCollectionView: UICollectionView {

    var data = [PickupWord]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didChange: ((_ selected: [Int]) -> Void)?
    var selected = [Int]() {
        didSet {
            self.reloadData()
        }
    }
    
    var selectEnabled = true
    
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    init(frame: CGRect) {
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = 6
        let cellWidth: CGFloat = (frame.width - (cols - 1) * 8) / cols
        
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: cellWidth)
        collectionViewLayout.minimumLineSpacing = 8
        collectionViewLayout.minimumInteritemSpacing = 8
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        
        super.init(frame: frame, collectionViewLayout: collectionViewLayout)
        initView()
    }
    
    func initView() {
        self.dataSource = self
        self.delegate = self
        self.backgroundColor = .clear
        self.register(DiscoverPickupWordCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
    }
}

extension DiscoverPickupWordCollectionView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! DiscoverPickupWordCollectionViewCell
        let word = data[indexPath.row]
        cell.dataSource = (word, selected.contains(indexPath.row))
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if data[indexPath.row].active == false {
            return
        }

        if let index = selected.index(of: indexPath.row) {
            selected.remove(at: index)
        } else {
            if selectEnabled {
                selected.append(indexPath.row)
            } else {
                return
            }
        }
        
        if let did = didChange {
            did(selected)
        }
    }
}

class DiscoverPickupWordCollectionViewCell: UICollectionViewCell {
    
    var titleLabel: UILabel!
    var dataSource: (word: PickupWord, selected: Bool)! {
        didSet {
            renderView()
        }
    }
    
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
        titleLabel.setFont(Theme.font.text.withSize(18))
        titleLabel.textAlignment = .center
    }
    
    func renderView() {
        contentView.isHidden = !dataSource.word.active
        
        titleLabel.text = dataSource.word.text
        titleLabel.setTextColor(dataSource.selected ? Theme.color.pickup.cyan : Theme.color.pickup.black)
        contentView.backgroundColor = dataSource.selected ? Theme.color.pickup.cyanLight.withAlphaComponent(0.2) : Theme.color.grayBackground.withAlphaComponent(0.6)
//        contentView.layer.shadowOpacity = dataSource.selected ? 1 : 0
        
    }
    
}





