//
//  EditorViewController.swift
//  yard
//
//  Created by wen on 2018/8/19.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit
import Photos
import DKImagePickerController
import ExtensionKit

class EditorViewController: UIViewController {
    
    var navigationBar: UINavigationBar!
    var backButton: UIBarButtonItem!
    var doneButton: UIBarButtonItem!
    
    var textView: UITextView!
    var barView: UIView!
    
    var collectionView: TouchThroughCollectionView!
    var collectionViewLayout: UICollectionViewFlowLayout!
    
    var images = [DKAsset]()
    var imageUrls = [URL]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if textView.isFirstResponder {
            textView.resignFirstResponder()
        }
    }
    
    func initView() {
        view.backgroundColor = .white
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "发表")
        backButton = Shaper.addBackButton(navigationBar, action: #selector(self.handleBackButton))
        doneButton = UIBarButtonItem(title: "完成", style: .plain, target: self, action: #selector(self.handleDoneButton))
        navigationBar.topItem?.rightBarButtonItem = doneButton
        
        textView = UITextView()
        view.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.height.equalTo(100)
        }
        textView.setFont(14)
        textView.setTextColor(Theme.textColor.darkGray)
        textView.addPlaceholder("分享新鲜事..")
        textView.delegate = self
        
        barView = UIView()
        view.addSubview(barView)
        barView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(32)
        }
        //barView.backgroundColor = Theme.color.grayBackground
        
        
        collectionView = Shaper.createDefaultCollectionView(view.frame.width - 32, count: 4, cellSpacing: 4)
        collectionViewLayout = collectionView.collectionViewLayout as! UICollectionViewFlowLayout
        collectionViewLayout.minimumLineSpacing = 4
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
            make.top.equalTo(textView.snp.bottom).offset(8)
            make.height.equalTo(collectionViewLayout.itemSize.height * 2 + collectionViewLayout.minimumLineSpacing)
        }
        collectionView.register(EditorCollectionViewImageCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.register(EditorCollectionViewEmptyCell.self, forCellWithReuseIdentifier: "Empty")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        view.bringSubview(toFront: navigationBar)
    }
    
    @objc func handleBackButton() {
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func handleDoneButton() {
        let content = textView.text ?? ""
        if content != "" || !imageUrls.isEmpty {
            createPost(content, images: imageUrls)
        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    func createPost(_ content: String, images: [URL]) {
        guard let user = AuthServive.user else {
            return
        }
        _ = PostService.createPost(uid: user.id, content: content, images: images).then{ response -> Void in
            if response["status"].boolValue {
                self.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    func insertImage(_ image: UIImage) {
        let text = NSMutableAttributedString(attributedString: textView.attributedText)
        let imageAttachment = NSTextAttachment(data: nil, ofType: nil)
        imageAttachment.image = image
        imageAttachment.bounds = CGRect(x: 0, y: 0, width: textView.font!.lineHeight, height: textView.font!.lineHeight)
        
        
        text.insert(NSAttributedString(attachment: imageAttachment), at: textView.selectedRange.location)
        textView.attributedText = text
    }
    
    func presentImagePicker() {
        let imagePicker = DKImagePickerController()
        let config = DKImageAssetExporterConfiguration()
        imagePicker.exporter = DKImageAssetExporter(configuration: config)
        imagePicker.didSelectAssets = {(assets: [DKAsset]) in
            self.imageUrls = []
            self.images = assets
            
//            for asset in assets {
//                let phAsset = asset.originalAsset!
//                let resources = PHAssetResource.assetResources(for: phAsset)
//                let path = NSTemporaryDirectory().appending(resources[0].originalFilename)
//
//                asset.writeImageToFile(path, completeBlock: { (success) in
//                    if success {
//                        self.imageUrls.append(URL(fileURLWithPath: path))
//                    } else {
//                        print("writeImageToFile failure")
//                    }
//                })
//            }
            imagePicker.exporter?.exportAssetsAsynchronously(assets: assets, completion: { (result) in
                for a in assets {
                    if let url = a.localTemporaryPath {
                        self.imageUrls.append(url)
                    }
                }
                
            })
            
            self.collectionView.reloadData()
        }
        self.present(imagePicker, animated: true, completion: nil)
    }
}

extension EditorViewController: UITextViewDelegate {
}

extension EditorViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count + 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row < images.count {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! EditorCollectionViewImageCell
            let layout = collectionView.collectionViewLayout as! UICollectionViewFlowLayout
            let asset = images[indexPath.row]
            
            asset.fetchImage(with: layout.itemSize.toPixel(), completeBlock: { image, info in
                if let image = image {
                    cell.imageView.image = image.resize(to: self.collectionViewLayout.itemSize, type: 1)
                } else {
                    cell.imageView.image = image
                }
                
            })
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Empty", for: indexPath) as! EditorCollectionViewEmptyCell
            
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == images.count {
            self.presentImagePicker()
        }
    }
}

class EditorCollectionViewImageCell: UICollectionViewCell {
    
    var imageView: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        
        //        contentView.layer.addBorder(Theme.color.darkBorder)
        
        imageView = UIImageView()
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
    }
}

class EditorCollectionViewEmptyCell: UICollectionViewCell {
    
    var addLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        self.layer.addDashBorder(Theme.color.darkBorder, thickness: 1, dashPattern: [6, 4])
        addLabel = UILabel()
        self.addSubview(addLabel)
        addLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        addLabel.textColor = Theme.color.darkBorder
        addLabel.font = UIFont.ionicon(of: 48)
        addLabel.text = String.ionicon(with: .iosAdd)
    }
}
