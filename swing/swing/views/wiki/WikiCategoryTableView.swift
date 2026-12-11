//
//  WikiCategoryTableView.swift
//  yard
//
//  Created by wen on 2018/4/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class WikiCategoryTableView: WikiCollectionTableView {

    override func initView() {
        super.initView()
        self.register(WikiCategoryTableViewCell.self, forCellReuseIdentifier: "Category")
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Category", for: indexPath) as! WikiCategoryTableViewCell
        let group = data[indexPath.row]
        
        cell.titleLabel.text = group.type
        cell.dataSource = group.items
        cell.didSelected = didSelected
        return cell
    }
    
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let group = data[indexPath.row]
        let cols: CGFloat = DeviceInfo.resolution.width >= 375 ? 5 : 4
        let rows: CGFloat = CGFloat(ceil(Double(group.items.count)/Double(cols)))
        return rows * 72 + 12 + 32 + 16 + (rows - 1) * 4
    }

}

class WikiCategoryTableViewCell: WikiCollectionTableViewCell {
    var titleView: UIView!
    var titleLabel: UILabel!
    var lineView: UIView!
    
    override func initView() {
        cols = 5
        rowHeight = 72
        super.initView()
        
        titleView = UIView()
        contentView.addSubview(titleView)
        titleView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(12)
            make.height.equalTo(32)
        }
        titleView.backgroundColor = Theme.color.content
        
        titleLabel = UILabel()
        titleView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(8)
        }
        titleLabel.setFont(13)
        titleLabel.setTextColor(Theme.textColor.b2)
        
        lineView = UIView()
        contentView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
            make.height.equalTo(0.6)
        }
        lineView.backgroundColor = Theme.color.separator.light
        
        collectionView.snp.updateConstraints { (make) in
            make.top.equalToSuperview().offset(12 + 32)
        }
        
        collectionView.register(WikiCategoryCollectionViewCell.self, forCellWithReuseIdentifier: "Category")
    }
    
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Category", for: indexPath) as! WikiCategoryCollectionViewCell
        
        cell.dataSource = dataSource[indexPath.row]
        return cell
    }
}

class WikiCategoryCollectionViewCell: WikiCollectionCollectionViewCell {
    override func initView() {
        super.initView()
        
        iconLabel.snp.updateConstraints { (make) in
            make.width.equalTo(28)
            make.height.equalTo(28)
        }
        iconLabel.layer.cornerRadius = 14
        iconLabel.setFont(Theme.font.poem.withSize(22))
        
        titleLabel.setFont(Theme.font.text.withSize(14))
        titleLabel.snp.updateConstraints { (make) in
            make.top.equalTo(iconLabel.snp.bottom).offset(8)
        }
        titleLabel.textColor = Theme.textColor.b1
    }
    
    override func renderView() {
        super.renderView()
        let colors = WikiService.getIconColorForCollection(collection: dataSource)
        
        if let c = colors {
            iconLabel.backgroundColor = c.dark.withAlphaComponent(0.2) //c.dark//.change(ratio: -0.2)
            if iconLabel.backgroundColor == Theme.color.yixinList.purple.dark {
                iconLabel.backgroundColor = iconLabel.backgroundColor?.withAlphaComponent(0.7)
            }
            if iconLabel.backgroundColor == Theme.color.yixinList.purpleDark.dark {
                iconLabel.backgroundColor = iconLabel.backgroundColor?.withAlphaComponent(0.7)
            }
            iconLabel.textColor = Theme.textColor.b1 // c.dark //.change(ratio: -0.2) // Theme.textColor.w1 //
        }
    }
}



