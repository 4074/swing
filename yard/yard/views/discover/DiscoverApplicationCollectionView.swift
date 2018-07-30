//
//  DiscoverApplicationCollectionView.swift
//  yard
//
//  Created by wen on 2018/3/27.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverApplicationCollectionView: UICollectionView {

    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        
    }

}

class DiscoverApplicationCollectionViewCell: UICollectionViewCell {
    
    var imageView: UIImage!
    var nameLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        
    }
}




