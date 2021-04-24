//
//  PictureView.swift
//  yard
//
//  Created by wen on 2018/8/31.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import JXPhotoBrowser

class PictureView: UIView {
    static let spacing: CGFloat = 4
    
    var collectionView: UICollectionView!
    var itemSize: CGSize = CGSize(width: 60, height: 60)
    var thumbnail: [String] = []
    var data: [String] = []
    var width: CGFloat = 0
    var imageViews: [UIImageView] = []
    
    var controller: UIViewController?
    var insets: UIEdgeInsets = .zero
    
    init(width: CGFloat, data: [String], insets: UIEdgeInsets = .zero) {
        super.init(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        self.width = width
        self.insets = insets
        
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = PictureView.spacing
        layout.minimumLineSpacing = PictureView.spacing
        layout.itemSize = itemSize
        collectionView = UICollectionView(frame: frame, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        self.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview().inset(insets)
        }
        collectionView.register(PictureCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
        collectionView.delegate = self
        
    }
    
    func render(data: [String], thumbnail: [String], size: [CGSize]) {
        self.data = data
        self.thumbnail = thumbnail
        
        let sizes = PictureView.computeSize(width: width, data: data, size: size)
        frame = CGRect(origin: frame.origin, size: sizes.view)
        itemSize = sizes.item
        
        collectionView.reloadData()
    }
    
    static func computeSize(width: CGFloat, data: [String], size: [CGSize]) -> (view: CGSize, item: CGSize) {
        var itemWidth = floor((width - 2 * spacing) / 3)
        var itemHeight = itemWidth
        var cols: Int = min(data.count, 3)
        var rows: Int = 0
        
        if data.count == 1 {
            itemWidth = (itemWidth + spacing) * 2
            itemHeight = itemWidth
            if let s = size.first {
                if s.height >= s.width {
                    itemWidth = itemHeight * (s.width / s.height)
                } else {
                    itemHeight = itemWidth * (s.height / s.width)
                }
            }
        }
        
        if data.count == 4 {
            cols = 2
            rows = 2
        } else {
            rows = cols == 0 ? 0 : Int(ceil(Double(data.count) / Double(cols)))
        }
        
        let viewSize = CGSize(width: max(CGFloat(cols - 1) * spacing + CGFloat(cols) * itemWidth, 0), height: max(CGFloat(rows - 1) * spacing + CGFloat(rows) * itemHeight, 0))
        
        return (viewSize, CGSize(width: itemWidth, height: itemHeight))
    }
    
    func displayImages(index: Int) {
        let loader = JXKingfisherLoader()
        let dataSource = JXNetworkingDataSource(photoLoader: loader, numberOfItems: { () -> Int in
            return self.data.count
        }, placeholder: { (_) -> UIImage? in
            let cell = self.collectionView?.cellForItem(at: IndexPath(item: index, section: 0)) as? PictureCollectionViewCell
            return cell?.imageView.image
        }) { (index) -> String? in
            return self.data[index]
        }
        
        let trans = JXPhotoBrowserZoomTransitioning { (browser, index, view) -> CGRect? in
            let indexPath = IndexPath(item: index, section: 0)
            guard let cell = self.collectionView.cellForItem(at: indexPath) as? PictureCollectionViewCell else {
                return nil
            }
            let r = JXPhotoBrowserZoomTransitioning.resRect(oriRes: cell.imageView!, to: view)
            return CGRect(x: r.minX, y: r.minY, width: r.width, height: self.data.count == 1 ? r.height : r.width)
        }
        
        dataSource.registerCell(for: collectionView)
        let browser = JXPhotoBrowser(dataSource: dataSource, delegate: JXDefaultPageControlDelegate(), transDelegate: trans)
        browser.show(pageIndex: index)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension PictureView: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        return itemSize
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return thumbnail.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! PictureCollectionViewCell
        let item = thumbnail[indexPath.row]
        
        imageViews.append(cell.imageView)
        
        cell.render(size: itemSize, url: item)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        displayImages(index: indexPath.row)
    }
}

class PictureCollectionViewCell: UICollectionViewCell {
    var imageView: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.masksToBounds = true
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(size: CGSize, url: String) {
        imageView.frame = CGRect(origin: .zero, size: size)
        imageView.image = nil
        Shaper.setImage(imageView: imageView, url: url)
    }
}
