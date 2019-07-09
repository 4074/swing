//
//  WikiCollectionTableView.swift
//  yard
//
//  Created by wen on 2018/3/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCollectionTableView: UITableView {
    
    var data = [WikiCollectionGroup]() {
        didSet {
            self.reloadData()
        }
    }
    
    var didSelected: ((_ data: WikiCollectionItem, _ cell: UICollectionViewCell?) -> Void)?
    
    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setTableView(self)
        backgroundColor = Theme.color.background
        self.separatorStyle = .none
        self.tableFooterView = UIView()
        self.register(WikiCollectionTableViewCell.self, forCellReuseIdentifier: "Cell")
        self.dataSource = self
        self.delegate = self
    }
}

extension WikiCollectionTableView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiCollectionTableViewCell
        let group = data[indexPath.row]
        
//        cell.titleLabel.text = group.type
        cell.dataSource = group.items
        cell.didSelected = didSelected
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let group = data[indexPath.row]
        let cols: CGFloat = DeviceInfo.resolution.width >= 375 ? 4 : 3
        let rows: CGFloat = CGFloat(ceil(Double(group.items.count)/Double(cols)))
        return rows * 92 + 12 + 16 + (rows - 1) * 4
    }
    
    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}

class WikiCollectionTableViewCell: UITableViewCell {
    
//    var titleLabel: UILabel!
    var cols: CGFloat = 4
    var rowHeight: CGFloat = 92
    var collectionView: UICollectionView!
    var dataSource = [WikiCollectionItem]() {
        didSet {
            collectionView.reloadData()
        }
    }
    
    var didSelected: ((_ data: WikiCollectionItem, _ cell: UICollectionViewCell?) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setTableViewCell(self)
        backgroundColor = Theme.color.background
        let collectionViewLayout = UICollectionViewFlowLayout()
        let cols: CGFloat = DeviceInfo.resolution.width >= 375 ? self.cols : (self.cols - 1)
        let cellWidth: CGFloat = (DeviceInfo.resolution.width - 16 - (cols - 1) * 4) / cols
        
        collectionViewLayout.itemSize = CGSize(width: cellWidth, height: rowHeight)
        collectionViewLayout.minimumLineSpacing = 4
        collectionViewLayout.minimumInteritemSpacing = 2
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: collectionViewLayout)
        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview()
        }
        collectionView.isScrollEnabled = false
        collectionView.backgroundColor = Theme.color.content
        collectionView.register(WikiCollectionCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
        collectionView.delegate = self
    }
}

extension WikiCollectionTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! WikiCollectionCollectionViewCell
        
        cell.dataSource = dataSource[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let collection = dataSource[indexPath.row]
        if let did = didSelected {
            did(collection, collectionView.cellForItem(at: indexPath))
        }
    }
}

class WikiCollectionCollectionViewCell: UICollectionViewCell {
    
    var iconLabel: UILabel!
    var titleLabel: UILabel!
    var dataSource: WikiCollectionItem! {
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
        iconLabel = UILabel()
        contentView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().inset(12)
            make.width.equalTo(32)
            make.height.equalTo(32)
        }
        iconLabel.layer.cornerRadius = 16
        iconLabel.layer.masksToBounds = true
        iconLabel.backgroundColor = Theme.color.blue
        iconLabel.setFont(Theme.font.text.withSize(18))
        iconLabel.setTextColor(Theme.textColor.w1)
        iconLabel.textAlignment = .center
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(iconLabel.snp.bottom).offset(12)
        }
        titleLabel.setFont(Theme.font.text.withSize(14))
        titleLabel.setTextColor(Theme.textColor.b1)
        titleLabel.textAlignment = .center
    }
    
    func renderView() {
        titleLabel.text = dataSource.title
        iconLabel.text = String(dataSource.title[..<dataSource.title.index(dataSource.title.startIndex, offsetBy: 1)])
        
        var c: (light: UIColor, dark: UIColor) = (Theme.textColor.b3, Theme.textColor.b1)
        
        switch dataSource.title {
        case "小学诗词":
            c = Theme.color.yixinEditor.green
        case "初中诗词":
            c = Theme.color.yixinEditor.cyanLight
        case "高中诗词":
            c = Theme.color.yixinEditor.orange
        case "唐诗三百":
            c = Theme.color.yixinEditor.blue
        case "宋词三百":
            c = Theme.color.yixinEditor.purple
        case "古诗十九":
            c = Theme.color.yixinEditor.cyan
        case "诗经":
            c = Theme.color.yixinEditor.yellow
        case "楚辞":
            c = Theme.color.yixinEditor.cyanLight
        case "乐府":
            c = Theme.color.yixinEditor.green
        default:
            break
        }
        
        iconLabel.backgroundColor = c.light
        iconLabel.textColor = Theme.textColor.w1
    }
}
