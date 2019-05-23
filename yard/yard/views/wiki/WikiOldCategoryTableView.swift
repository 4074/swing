//
//  WikiOldCategoryTableView.swift
//  yard
//
//  Created by wen on 2018/3/5.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiOldCategoryTableView: UITableView {

    var data = [WikiCollectionGroup]() {
        didSet {
            self.reloadData()
        }
    }
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.separatorStyle = .none
        self.tableFooterView = UIView()
        self.register(WikiOldCategoryTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.dataSource = self
        self.delegate = self
    }
}

extension WikiOldCategoryTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiOldCategoryTableViewCell
        let group = data[indexPath.row]
        
        cell.titleLabel.text = group.type
        cell.dataSource = group.items
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let group = data[indexPath.row]
        let cols: CGFloat = DeviceInfo.resolution.width > 320 ? 4 : 3
        let rows: CGFloat = CGFloat(ceil(Double(group.items.count)/Double(cols)))
        return rows * 120 + 16 + 16 + 16 + 16 + (rows - 1) * 4
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}

class WikiOldCategoryTableViewCell: UITableViewCell {
    
    var titleLabel: UILabel!
    var collectionView: UICollectionView!
    var dataSource = [WikiCollectionItem]() {
        didSet {
            collectionView.reloadData()
        }
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.height.equalTo(16)
        }
        titleLabel.setFont(14)
        titleLabel.setTextColor(Theme.color.tint)
        
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = DeviceInfo.resolution.width > 320 ? 4 : 3
        let cellWidth: CGFloat = (DeviceInfo.resolution.width - 16 - (cols - 1) * 4) / cols
        
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: 120)
        collectionViewLayout.minimumLineSpacing = 4
        collectionViewLayout.minimumInteritemSpacing = 2
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: collectionViewLayout)
        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
            make.bottom.equalToSuperview()
        }
        collectionView.isScrollEnabled = false
        collectionView.backgroundColor = .clear
        collectionView.register(WikiOldCategoryCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
    }
}

extension WikiOldCategoryTableViewCell: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! WikiOldCategoryCollectionViewCell
        
        cell.dataSource = dataSource[indexPath.row]
        return cell
    }
}

class WikiOldCategoryCollectionViewCell: UICollectionViewCell {
    
    var borderView: UIView!
    var titleLabel: UILabel!
    var descriptionLabel: UILabel!
    var dataSource: WikiCollectionItem! {
        didSet {
            titleLabel.text = dataSource.title
            descriptionLabel.text = dataSource.description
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
        borderView = UIView()
        contentView.addSubview(borderView)
        borderView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(60)
            make.height.equalTo(2)
        }
        borderView.backgroundColor = Theme.color.lightGrayBorder
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview().offset(-16)
            make.top.equalTo(borderView.snp.bottom).offset(12)
            make.width.equalTo(24)
        }
        titleLabel.setFont(Theme.font.poem.withSize(20))
        titleLabel.setTextColor(Theme.textColor.black)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(titleLabel.snp.trailing).offset(8)
            make.top.equalTo(titleLabel)
            make.width.equalTo(16)
        }
        descriptionLabel.setFont(Theme.font.text.withSize(12))
        descriptionLabel.setTextColor(Theme.textColor.lightGray)
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0
    }
}





