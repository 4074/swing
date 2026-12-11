//
//  DiscoverPickupAnswerCollectionView.swift
//  yard
//
//  Created by wen on 2018/4/13.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupAnswerCollectionView: UICollectionView {
    
    var data = [String]() {
        didSet {
            self.reloadData()
        }
    }
    var disableIndex: [Int] = []
    
    var textColor: UIColor = DiscoverPickupListViewController.textColor {
        didSet {
            self.reloadData()
        }
    }
    var itemSize: CGSize!
    
    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    init(frame: CGRect) {
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = 7
        let cellWidth: CGFloat = (frame.width - (cols - 1) * 8) / cols
        
        self.itemSize = CGSize(width: cellWidth, height: cellWidth)
        collectionViewLayout.itemSize = itemSize
        collectionViewLayout.minimumLineSpacing = 8
        collectionViewLayout.minimumInteritemSpacing = 8
        collectionViewLayout.sectionInset = .zero
        
        super.init(frame: frame, collectionViewLayout: collectionViewLayout)
        initView()
    }
    
    func initView() {
        self.dataSource = self
        self.delegate = self
        self.backgroundColor = .clear
        self.register(DiscoverPickupAnswerCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
    }
}

extension DiscoverPickupAnswerCollectionView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! DiscoverPickupAnswerCollectionViewCell
        
//        let cell = DiscoverPickupAnswerCollectionViewCell(frame: CGRect(x: 0, y: 0, width: itemSize.width, height: itemSize.height))
        if disableIndex.contains(indexPath.row) {
            cell.backgroundColor = Theme.color.white.withAlphaComponent(0.2)
        }
        
        let s = data[indexPath.row]
        cell.titleLabel.text = s
        cell.backgroundColor = nil
        
        
        cell.titleLabel.textColor = textColor
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        
        // Make sure that the number of items is worth the computing effort.
        guard let flowLayout = collectionViewLayout as? UICollectionViewFlowLayout,
            let dataSourceCount = collectionView.dataSource?.collectionView(collectionView, numberOfItemsInSection: section),
            dataSourceCount > 0 else {
                return .zero
        }
        
        let cellCount = CGFloat(dataSourceCount)
        let itemSpacing = flowLayout.minimumInteritemSpacing
        let cellWidth = flowLayout.itemSize.width + itemSpacing
        var insets = flowLayout.sectionInset
        
        
        // Make sure to remove the last item spacing or it will
        // miscalculate the actual total width.
        let totalCellWidth = ceil((cellWidth * cellCount) - itemSpacing)
        let contentWidth = collectionView.frame.size.width - collectionView.contentInset.left - collectionView.contentInset.right
        
        
        // If the number of cells that exist take up less room than the
        // collection view width, then center the content with the appropriate insets.
        // Otherwise return the default layout inset.
        guard totalCellWidth < contentWidth else {
            return insets
        }
        
        
        // Calculate the right amount of padding to center the cells.
        let padding = (contentWidth - totalCellWidth) / 2.0
        insets.left = padding
        insets.right = padding
        return insets
    }
}

class DiscoverPickupAnswerCollectionViewCell: UICollectionViewCell {
    
    var background: MiBackgroundView!
    var titleLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        let color = Theme.color.black.withAlphaComponent(0.2)
        background = MiBackgroundView(frame: self.frame, lineColor: color, borderColor: color, lineWidth: 0.6, borderWidth: 0.6)
        contentView.addSubview(background)
        background.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        titleLabel.setFont(Theme.font.text.withSize(18))
        titleLabel.setTextColor(Theme.color.black)
        titleLabel.textAlignment = .center
    }
    
}

