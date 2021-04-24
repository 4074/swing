//
//  SharePostViewController.swift
//  yard
//
//  Created by wen on 2019/1/6.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import UIKit

class SharePostViewController: ShareViewController {

    var post: PostItem!
    var imageWrapView: UIView?
    var imageScrollView: UIScrollView!
    var imageContentView: UIView!
    var imagePageControl: UIPageControl!
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func initView() {
        title = "分享动态"
        super.initView()
        renderView()
    }

    func renderView() {
        let cardView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 600))
        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(32)
            make.height.equalTo(600)
        }
        cardView.backgroundColor = Theme.color.content

        cardView.layer.shadowColor = Theme.color.black.cgColor
        cardView.layer.shadowRadius = 16
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = .zero
        cardView.layer.roundCornersWithShadow(radius: 8)
        
        var height: CGFloat = 0
        
        let avatarView = AvatarNameView(avatar: post.author.avatar, name: post.author.username, avatarSize: 24, fontSize: 14, spacing: 8)
        cardView.addSubview(avatarView)
        avatarView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalToSuperview().inset(16)
            make.width.equalTo(avatarView.frame.width)
            make.height.equalTo(avatarView.frame.height)
        }
        avatarView.nameLabel.font = Theme.font.medium.withSize(14)
        avatarView.nameLabel.textColor = Theme.textColor.b1
        height += 16 + avatarView.frame.height
        
        let dateLabel = UILabel()
        cardView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(avatarView)
        }
        dateLabel.font = Theme.font.text.withSize(12)
        dateLabel.textColor = Theme.textColor.b2
        dateLabel.text = Utils.getDateText(time: post.date, format: "yyyy/M/d")
        
        let contentLabel = UILabel()
        var attributes = PostTableViewCell.getContentTextAttributes()
        attributes[NSAttributedString.Key.font] = Theme.font.text.withSize(16)
        
        var contentHeight = post.content.height(width: cardView.frame.width - 32, attributes: attributes)
        contentHeight = post.content.isEmpty ? 0 : contentHeight
        contentLabel.font = Theme.font.text.withSize(16)
        contentLabel.textColor = Theme.textColor.b1
        contentLabel.numberOfLines = 0
        contentLabel.attributedText = NSAttributedString(string: post.content, attributes: attributes)
        cardView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(avatarView.snp.bottom).offset(post.content.isEmpty ? 0 : 16)
            make.height.equalTo(contentHeight)
        }
        
        if !post.content.isEmpty {
            height += 16 + contentHeight
        }
        
        if let _ = post.images.first, let s = post.imageSizes.first {
            let imageSize = CGSize(width: cardView.frame.width, height: (cardView.frame.width / s.width) * s.height)
            
            imageWrapView = UIView()
            cardView.addSubview(imageWrapView!)
            imageWrapView!.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.top.equalTo(contentLabel.snp.bottom).offset(8)
                make.height.equalTo(imageSize.height + 8)
            }
            
            imageScrollView = UIScrollView()
            imageWrapView?.addSubview(imageScrollView)
            imageScrollView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                make.top.equalToSuperview().offset(8)
                make.bottom.equalToSuperview()
            }
            imageScrollView.isPagingEnabled = true
            imageScrollView.showsHorizontalScrollIndicator = false
            imageScrollView.delegate = self
            
            imageContentView = UIView()
            imageScrollView.addSubview(imageContentView)
            imageContentView.snp.makeConstraints { (make) in
                make.edges.equalToSuperview()
                make.centerY.equalToSuperview()
                make.width.equalTo(cardView.frame.width * CGFloat(post.images.count))
            }
            
            for (i, image) in post.images.enumerated() {
                let imageView = UIImageView(frame: CGRect(origin: .zero, size: imageSize))
                imageContentView.addSubview(imageView)
                imageView.snp.makeConstraints { (make) in
                    make.leading.equalToSuperview().inset(imageView.frame.width * CGFloat(i))
                    make.top.equalToSuperview().offset(8)
                    make.height.equalTo(imageView.frame.height)
                    make.width.equalTo(imageView.frame.width)
                }
                imageView.contentMode = .scaleAspectFill
                imageView.clipsToBounds = true
                Shaper.setImage(imageView: imageView, url: image)
            }
            
            imagePageControl = UIPageControl()
            imagePageControl.pageIndicatorTintColor = Theme.textColor.w3
            imagePageControl.currentPageIndicatorTintColor = Theme.textColor.w1
            imagePageControl.numberOfPages = post.images.count
            imagePageControl.currentPage = 0
            imagePageControl.hidesForSinglePage = true
            imageWrapView?.addSubview(imagePageControl)
            imagePageControl.snp.makeConstraints { (make) in
                make.centerX.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(40)
            }
            imagePageControl.layer.opacity = 0.6
            
            height += 16 + imageSize.height
        }
        
        var poetryView: PostPoetryView?
        if let poetry = post.poetry {
            let config = PostPoetryViewConfig(titleSpacing: 8)
            poetryView = PostPoetryView(frame: CGRect(x: 0, y: 0, width: cardView.frame.width - 16, height: PostPoetryView.minHeight), config: config)
            
            poetryView?.backgroundColor = nil
            poetryView?.isUserInteractionEnabled = false
            poetryView?.titleLabel.font = Theme.font.medium.withSize(17)
            poetryView?.titleLabel.textColor = Theme.textColor.b1
            poetryView?.contentLabel.numberOfLines = 0
            
            var attributes = PostPoetryView.getContentTextAttributes()
            attributes[NSAttributedString.Key.font] = Theme.font.text.withSize(16)
            poetryView?.contentLabel.textColor = Theme.textColor.b1
            poetryView?.lineView.isHidden = true
            poetryView?.render(data: poetry, attributes: attributes, maxHeight: 10000)
            
            cardView.addSubview(poetryView!)
            poetryView!.snp.makeConstraints { (make) in
                make.leading.equalToSuperview().inset(8)
                make.trailing.equalToSuperview().inset(8)
                make.top.equalTo((imageWrapView ?? contentLabel).snp.bottom).offset(16)
                make.height.equalTo(poetryView!.frame.height)
            }
            
            height += 16 + poetryView!.frame.height
            height += 32
        } else {
            imageWrapView?.layer.cornerRadius = 8
            imageWrapView?.layer.masksToBounds = true
        }
        
        cardView.snp.updateConstraints { (make) in
            make.height.equalTo(height)
        }
        
        contentView.snp.updateConstraints { (make) in
            make.height.equalTo(height + 32 + 24 + 24)
        }
        
        renderFooter()
        
        showShare(delay: 0.4)
    }
    
    override func beforeShare() {
        super.beforeShare()
        if imageWrapView != nil {
            imagePageControl.layer.opacity = 0
        }
    }
    
    override func afterShare() {
        super.afterShare()
        if imageWrapView != nil {
            imagePageControl.layer.opacity = 0.6
        }
    }
    
    func renderFooter() {
        let logoView = LogoView()
        logoView.render()
        contentView.addSubview(logoView)
        logoView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().inset(12)
            make.width.equalTo(logoView.frame.width)
            make.height.equalTo(logoView.frame.height)
        }
    }
}

extension SharePostViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageNumber = round(scrollView.contentOffset.x / (view.frame.width - 32))
        imagePageControl.currentPage = Int(pageNumber)
    }
}
