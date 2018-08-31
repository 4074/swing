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
    var collectionView: UICollectionView!
    var spacing: CGFloat = 8
    var itemSize: CGSize = CGSize(width: 60, height: 60)
    var cols: Int = 3
    var rows: Int = 0
    var data: [String] = []
    var width: CGFloat = 0
    var browser: PhotoBrowser!
    var imageViews: [UIImageView] = []
    
    var controller: UIViewController?
    
    init(width: CGFloat, data: [String]) {
        super.init(frame: CGRect(x: 0, y: 0, width: width, height: 100))
        self.width = width
        
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.itemSize = itemSize
        collectionView = UICollectionView(frame: frame, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        self.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        collectionView.register(PictureCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
        collectionView.delegate = self
    }
    
    func render(data: [String]) {
        self.data = data
        var itemWidth = (width - 2 * spacing) / 3
        if data.count == 1 {
            itemWidth = (itemWidth + spacing) * 2
        }
        
        if data.count == 4 {
            cols = 2
            rows = 2
        } else {
            rows = Int(ceil(Double(data.count) / Double(cols)))
        }
        
        frame = CGRect(x: frame.minX, y: frame.minY, width: CGFloat(cols - 1) * spacing + CGFloat(cols) * itemWidth, height: CGFloat(rows - 1) * spacing + CGFloat(rows) * itemWidth)
        itemSize = CGSize(width: itemWidth, height: itemWidth)
        
        collectionView.reloadData()
    }
    
    func displayImages(index: Int) {
        browser = PhotoBrowser()
        browser.animationType = .scale
        browser.photoBrowserDelegate = self
        browser.plugins.append(DefaultPageControlPlugin())
        browser.originPageIndex = index
        browser.show(from: controller)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension PictureView: PhotoBrowserDelegate {
    
    func numberOfPhotos(in photoBrowser: PhotoBrowser) -> Int {
        return data.count
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, highQualityUrlForIndex index: Int) -> URL? {
        return URL(string: data[index])
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, rawUrlForIndex index: Int) -> URL? {
        return nil
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, localImageForIndex index: Int) -> UIImage? {
        return nil
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, thumbnailImageForIndex index: Int) -> UIImage? {
        let cell = collectionView?.cellForItem(at: IndexPath(item: index, section: 0)) as? PictureCollectionViewCell
        return cell?.imageView.image
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, thumbnailViewForIndex index: Int) -> UIView? {
        return collectionView?.cellForItem(at: IndexPath(item: index, section: 0))
    }
}

extension PictureView: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        return itemSize
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! PictureCollectionViewCell
        let item = data[indexPath.row]
        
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
        Shaper.setImage(imageView: imageView, url: url)
    }
}
