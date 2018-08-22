//
//  DiscoverPostTableViewCell.swift
//  yard
//
//  Created by wen on 2018/8/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPostTableViewCell: UITableViewCell {
    
    var avatarImageView: UIImageView!
    var nameLabel: UILabel!
    var wrapView: UIView!
    var dateLabel: UILabel!
    var textView: UITextView!
    var pictureView: DiscoverPostPictureView!
    var poetryView: DiscoverPostPoetryView!
    var actionView: DiscoverPostActionView!
    var lineView: UIView!
    
    var spacing: CGFloat = 12
    var lineHeight: CGFloat = 12
    let width: CGFloat = DeviceInfo.resolution.width
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
        lineView = UIView()
        contentView.addSubview(lineView)
        lineView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(lineHeight)
        }
        lineView.backgroundColor = Theme.color.grayBackground
        
        avatarImageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        contentView.addSubview(avatarImageView)
        avatarImageView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.width.equalTo(avatarImageView.frame.width)
            make.height.equalTo(avatarImageView.frame.height)
        }
        avatarImageView.layer.cornerRadius = avatarImageView.frame.width / 2
        avatarImageView.layer.masksToBounds = true
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalToSuperview().inset(spacing)
            make.bottom.equalTo(lineView.snp.top)
        }
        
        nameLabel = UILabel()
        wrapView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.centerY.equalTo(avatarImageView)
        }
        nameLabel.font = Theme.font.text.withSize(14)
        nameLabel.textColor = Theme.textColor.darkGray
        
        dateLabel = UILabel()
        wrapView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(nameLabel)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.gray
        
        textView = UITextView()
        wrapView.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(4)
            make.height.equalTo(20)
        }
        textView.font = Theme.font.text.withSize(16)
        textView.textColor = Theme.textColor.black
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.isScrollEnabled = false
        textView.isEditable = false
        
        pictureView = DiscoverPostPictureView(width: width - (20 + 24) * 2, data: [])
        wrapView.addSubview(pictureView)
        pictureView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalTo(textView.snp.bottom).offset(8)
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
        
        actionView = DiscoverPostActionView()
        wrapView.addSubview(actionView)
        actionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(4)
            make.height.equalTo(32)
        }
    }
    
    func render(data: PostItem) {
        if let url = URL(string: data.author.avatar) {
            avatarImageView.hnk_setImageFromURL(url)
        }
        nameLabel.text = data.author.username
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date)
        textView.text = data.content
        pictureView.render(data: data.images)
        pictureView.snp.updateConstraints { (make) in
            make.width.equalTo(pictureView.frame.width)
            make.height.equalTo(pictureView.frame.height)
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        lineView.backgroundColor = Theme.color.grayBackground
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        lineView.backgroundColor = Theme.color.grayBackground
    }
    
    static func computeHeight(data: PostItem) -> CGFloat {
        return data.images.count == 1 ? 330 : 220
    }
}

class DiscoverPostPictureView: UIView {
    var collectionView: UICollectionView!
    var spacing: CGFloat = 8
    var itemSize: CGSize = CGSize(width: 60, height: 60)
    var cols: Int = 3
    var rows: Int = 0
    var data: [String] = []
    var width: CGFloat = 0
    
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
        collectionView.register(DiscoverPostPictureCollectionViewCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.dataSource = self
        collectionView.delegate = self
    }
    
    func render(data: [String]) {
        self.data = data
        var itemWidth = (width - CGFloat(cols - 1)) / CGFloat(cols)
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
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension DiscoverPostPictureView: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        return itemSize
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! DiscoverPostPictureCollectionViewCell
        let item = data[indexPath.row]
        
        cell.render(size: itemSize, url: item)
        return cell
    }
    
}

class DiscoverPostPictureCollectionViewCell: UICollectionViewCell {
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

class DiscoverPostPoetryView: UIView {
    
}

class DiscoverPostActionView: UIView {
    
    var iconSize = CGSize(width: 20, height: 20)
    var buttonSize = CGSize(width: 60, height: 32)
    var buttons: [UIButton] = []
    var views: [UIView] = []
    
    var shareButton: UIButton!
    var likeButton: UIButton!
    var commentButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        shareButton = UIButton()
        self.addSubview(shareButton)
        shareButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: shareButton)
        shareButton.setImage(UIImage.ionicon(with: .iosOpenOutline, textColor: Theme.textColor.darkGray, size: iconSize), for: .normal)
        
        likeButton = UIButton()
        self.addSubview(likeButton)
        likeButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.centerX.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: likeButton)
        likeButton.setTitleColor(Theme.textColor.red, for: .normal)
        likeButton.setImage(UIImage.ionicon(with: .iosHeart, textColor: Theme.textColor.red, size: iconSize), for: .normal)
        likeButton.setTitle(" 999+", for: .normal)
        
        commentButton = UIButton()
        self.addSubview(commentButton)
        commentButton.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview()
            make.width.equalTo(buttonSize.width)
            make.height.equalTo(buttonSize.height)
        }
        styleButton(button: commentButton)
        commentButton.setImage(UIImage.ionicon(with: .iosTextOutline, textColor: Theme.textColor.darkGray, size: iconSize), for: .normal)
    }
    
    func styleButton(button: UIButton) {
        button.setTitleColor(Theme.textColor.darkGray, for: .normal)
        button.titleLabel?.font = Theme.font.text.withSize(14)
    }
}
