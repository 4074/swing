//
//  FlatSelector.swift
//  yard
//
//  Created by wen on 2018/3/26.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

struct FlatSelectorData {
    let key: String
    let title: String
    var data: [(key: String, title: String)]
}

class FlatSelector: UIView {
    
    var titleLabel: UILabel!
    var resultLabel: UILabel!
    var collectionView: UICollectionView!
    
    var colors: (normal: UIColor, active: UIColor)! = (Theme.textColor.darkGray, Theme.color.tint)
    var cols = 3
    var maxRows = 10
    var cellHeight: CGFloat = 30
    var needRenderNext = false
    var selectedKey: String? {
        didSet {
            collectionView.reloadData()
        }
    }
    var didChange: ((_ key: String, _ value: String) -> Void)?
    
    var dataSource: FlatSelectorData! {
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
        
    }
    
    func renderView() {
        titleLabel = UILabel()
        self.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(20)
        }
        titleLabel.font = UIFont.systemFont(ofSize: 14)
        titleLabel.textColor = Theme.textColor.black
        titleLabel.text = dataSource.title
        
        let rows = getCellRows()
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cellWidth: CGFloat = (self.frame.width - (CGFloat(cols) - 1) * 12) / CGFloat(cols)
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: cellHeight)
        collectionViewLayout.minimumLineSpacing = 12
        collectionViewLayout.minimumInteritemSpacing = 12
        collectionViewLayout.sectionInset = .zero
        
        collectionView = UICollectionView(
            frame: CGRect(x: 0, y: 0, width: self.frame.width, height: CGFloat(rows) * (cellHeight + collectionViewLayout.minimumLineSpacing) - collectionViewLayout.minimumLineSpacing),
            collectionViewLayout: collectionViewLayout
        )
        self.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.height.equalTo(collectionView.frame.height)
        }
        collectionView.backgroundColor = .clear
        collectionView.register(FlatSelectorCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        self.frame = CGRect(x: 0, y: 0, width: self.frame.width, height: 20 + 8 + collectionView.frame.height)
    }
    
    func getCellRows() -> Int {
        if dataSource.data.isEmpty {
            return 0
        }
        
        var rows = Int(ceil(Double(dataSource.data.count) / Double(cols)))
        if rows > maxRows {
            needRenderNext = true
            rows = maxRows
        } else {
            needRenderNext = false
        }
        return rows
    }
    
    func getCellNumber() -> Int {
        return needRenderNext ? getCellRows() * cols : dataSource.data.count
    }
}

extension FlatSelector: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return getCellNumber()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! FlatSelectorCollectionViewCell
        let item = dataSource.data[indexPath.row]
        
        cell.colors = self.colors
        cell.renderView(title: item.title, selected: selectedKey == item.key)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = dataSource.data[indexPath.row]
        if let change = didChange {
            change(dataSource.key, item.key)
        }
        selectedKey = item.key
    }
}

class FlatSelectorCollectionViewCell: UICollectionViewCell {
    
    var titleLabel: UILabel!
    var colors: (normal: UIColor, active: UIColor)!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        titleLabel.textAlignment = .center
        titleLabel.font = UIFont.ionicon(of: 13)
        titleLabel.layer.borderWidth = 1
        titleLabel.backgroundColor = Theme.color.grayBackgroundCellSelected
        titleLabel.layer.cornerRadius = 4
        titleLabel.layer.masksToBounds = true
    }
    
    func renderView(title: String, selected: Bool) {
        titleLabel.backgroundColor = selected ? UIColor.clear : Theme.color.grayBackgroundCellSelected
        titleLabel.textColor = selected ? colors.active : colors.normal
        titleLabel.text = selected ? (String.ionicon(with: .mdCheckmark) + " " + title) : title
        titleLabel.layer.borderColor = selected ? colors.active.cgColor : UIColor.groupTableViewBackground.cgColor
    }
}
