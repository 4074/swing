//
//  ShareViewController.swift
//  yard
//
//  Created by wen on 2018/8/14.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class ShareButtonView: UIView {

    var collectViewOne: ShareButtonCollectionView!
    var collectViewTwo: ShareButtonCollectionView!
    var cancelButton: UIButton!
    var backgroundView: UIView!
    var contentView: UIView!
    var contentHeight: CGFloat = 310
    var duration: TimeInterval = 0.4
    var animating: Bool = false
    var dataSourceOne = [
        ShareButtonDataItem(title: "微信", target: .Weixin, color: Theme.textColor.green, image: UIImage(named: "wx_128")),
        ShareButtonDataItem(title: "朋友圈", target: .WeixinTimeline, color: Theme.textColor.green, image: UIImage(named: "wxtl_128")),
        ShareButtonDataItem(title: "微博", target: .Weibo, color: Theme.color.red, image: UIImage(named: "weibo_128")),
        ShareButtonDataItem(title: "QQ", target: .QQ, color: Theme.color.blue, image: UIImage(named: "qq_128")),
        ShareButtonDataItem(title: "QQ空间", target: .QQZone, color: Theme.color.yellow, image: UIImage(named: "qqzone_128"))
    ]
    var dataSourceTwo = [
        ShareButtonDataItem(title: "保存图片", target: .Download, color: Theme.color.background, image: nil),
        ShareButtonDataItem(title: "更多", target: .More, color: Theme.color.background, image: nil)
    ]
    
    var didSelected: ((_ data: ShareButtonDataItem) -> Void)? {
        didSet {
            collectViewOne.didSelected = didSelected
            collectViewTwo.didSelected = didSelected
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
        isHidden = true
        
        backgroundView = UIView()
        self.addSubview(backgroundView)
        backgroundView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        backgroundView.backgroundColor = .clear
        let tap = UITapGestureRecognizer(target: self, action: #selector(hide))
        backgroundView.addGestureRecognizer(tap)
        
        contentView = UIView(frame: CGRect(x: 0, y: frame.height, width: frame.width, height: contentHeight))
        self.addSubview(contentView)
        contentView.backgroundColor = Theme.color.white
        
        collectViewOne = ShareButtonCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width, height: 80))
        contentView.addSubview(collectViewOne)
        collectViewOne.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview().inset(24)
            make.trailing.equalToSuperview()
            make.height.equalTo(collectViewOne.frame.height)
        }
        collectViewOne.data = dataSourceOne
        
        collectViewTwo = ShareButtonCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width, height: 80))
        contentView.addSubview(collectViewTwo)
        collectViewTwo.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalTo(collectViewOne.snp.bottom).offset(16)
            make.trailing.equalToSuperview()
            make.height.equalTo(collectViewTwo.frame.height)
        }
        collectViewTwo.data = dataSourceTwo
        
        cancelButton = UIButton()
        contentView.addSubview(cancelButton)
        cancelButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(88)
        }
        cancelButton.setTitle("取 消", for: .normal)
        cancelButton.setTitleColor(Theme.textColor.black, for: .normal)
        cancelButton.setTitleColor(Theme.textColor.darkGray, for: .highlighted)
        cancelButton.titleLabel?.font = Theme.font.text.withSize(16)
        cancelButton.addTarget(self, action: #selector(hide), for: .touchUpInside)
        cancelButton.contentEdgeInsets = UIEdgeInsets(top: -20, left: 0, bottom: 20, right: 0)
        
        let line = UIView()
        contentView.addSubview(line)
        line.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(cancelButton)
            make.height.equalTo(0.4)
        }
        line.backgroundColor = Theme.color.grayBorder
        
    }

    func show() {
        if animating {
            return
        }
        isHidden = false
        animating = true
        UIView.animate(withDuration: duration, delay: 0, options: .curveEaseInOut, animations: {
            self.contentView.frame = CGRect(x: 0, y: self.frame.height - self.contentHeight, width: self.frame.width, height: self.contentHeight)
            self.backgroundView.backgroundColor = Theme.color.black.withAlphaComponent(0.2)
        }) { (bool) in
            self.animating = false
        }
    }
    
    @objc
    func hide() {
        if animating {
            return
        }
        animating = true
        UIView.animate(withDuration: duration, animations: {
            self.contentView.frame = CGRect(x: 0, y: self.frame.height, width: self.frame.width, height: self.contentHeight)
            self.backgroundView.backgroundColor = .clear
        }) { (bool) in
            self.animating = false
            self.isHidden = true
        }
    }
}

struct ShareButtonDataItem {
    let title: String
    let target: ShareTarget
    let color: UIColor
    let image: UIImage?
}

enum ShareButtonCollectionViewTheme {
    case dark
    case white
}

class ShareButtonCollectionView: UICollectionView {
    
    static var itemSize: CGSize = CGSize(width: 64, height: 80)
    static var spacing: CGFloat = 14
    var theme: ShareButtonCollectionViewTheme = .white
    
    var didSelected: ((_ data: ShareButtonDataItem) -> Void)?
    
    var data: [ShareButtonDataItem] = [] {
        didSet {
            reloadData()
        }
    }
    
    init(frame: CGRect) {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = ShareButtonCollectionView.itemSize
        layout.minimumLineSpacing = ShareButtonCollectionView.spacing
        layout.scrollDirection = .horizontal
        super.init(frame: CGRect(x: 0, y: 0, width: frame.width, height: ShareButtonCollectionView.itemSize.height), collectionViewLayout: layout)
        
        showsHorizontalScrollIndicator = false
        contentInset = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 24)
        backgroundColor = .clear
        register(ShareButtonCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        dataSource = self
        delegate = self
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

extension ShareButtonCollectionView: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! ShareButtonCollectionViewCell
        let item = data[indexPath.row]
        
        cell.render(data: item, theme: theme)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = data[indexPath.row]
        if let d = didSelected {
            d(item)
        }
    }
}

class ShareButtonCollectionViewCell: UICollectionViewCell {
    
    var titleLabel: UILabel!
    var wrapView: UIView!
    var imageView: UIImageView!
    var iconLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview()
            make.width.equalTo(50)
            make.height.equalTo(50)
        }
        wrapView.layer.cornerRadius = 25
        wrapView.layer.masksToBounds = true
        
        imageView = UIImageView()
        wrapView.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
            make.width.equalTo(28)
            make.height.equalTo(28)
        }
        
        iconLabel = UILabel()
        wrapView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        iconLabel.font = UIFont.ionicon(of: 28)
        iconLabel.textColor = Theme.textColor.black
        
        titleLabel = UILabel()
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(wrapView.snp.bottom).offset(8)
        }
        titleLabel.font = Theme.font.text.withSize(12)
        titleLabel.textColor = Theme.textColor.darkGray
        titleLabel.textAlignment = .center
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(data: ShareButtonDataItem, theme: ShareButtonCollectionViewTheme) {
        
//        contentView.backgroundColor = theme == .white ? Theme.color.white : Theme.color.black
        titleLabel.textColor = theme == .white ? Theme.textColor.darkGray : Theme.textColor.white
        titleLabel.text = data.title
        iconLabel.textColor = theme == .white ? Theme.textColor.black : Theme.textColor.white
        wrapView.backgroundColor = data.color
        
        if data.target == .Download {
            imageView.image = nil
            iconLabel.text = String.ionicon(with: .iosDownloadOutline)
        } else if data.target == .More {
            imageView.image = nil
            iconLabel.text = String.ionicon(with: .iosMoreOutline)
        } else {
            iconLabel.text = ""
            imageView.image = data.image
        }
    }
    
}
