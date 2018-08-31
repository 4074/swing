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

class EditorViewController: BaseViewController {
    
    var closeButton: UIBarButtonItem!
    var doneButton: UIBarButtonItem!
    var poetryButton: UIButton!
    
    var textView: UITextView!
    var barView: UIView!
    
    var collectionView: TouchThroughCollectionView!
    var collectionViewLayout: UICollectionViewFlowLayout!
    
    var poetryView: DiscoverPostPoetryView!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var images = [DKAsset]()
    var imageUrls = [URL]()
    var poetry: WikiPoetryContent?
    
    var spacing: CGFloat = 24
    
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
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "")
        closeButton = Shaper.addCloseButton(navigationBar, action: #selector(self.handleBackButton))
        doneButton = UIBarButtonItem(title: "发表", style: .plain, target: self, action: #selector(self.handleDoneButton))
        navigationBar.topItem?.rightBarButtonItem = doneButton
        
        textView = UITextView()
        view.addSubview(textView)
        textView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.height.equalTo(100)
        }
        textView.font = Theme.font.text.withSize(16)
        textView.textContainerInset = .zero
        textView.contentInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.setTextColor(Theme.textColor.black)
        textView.addPlaceholder("分享新想法..")
        textView.delegate = self
        
        barView = UIView()
        view.addSubview(barView)
        barView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(32)
        }
//        barView.backgroundColor = Theme.color.grayBackground
        
        collectionView = Shaper.createDefaultCollectionView(view.frame.width - 48, count: 3, cellSpacing: 4)
        collectionViewLayout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout
        collectionViewLayout.minimumLineSpacing = 4
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(textView.snp.bottom).offset(8)
            make.height.equalTo(collectionViewLayout.itemSize.height)
        }
        collectionView.register(EditorCollectionViewImageCell.self, forCellWithReuseIdentifier: "Cell")
        collectionView.register(EditorCollectionViewEmptyCell.self, forCellWithReuseIdentifier: "Empty")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        poetryView = DiscoverPostPoetryView()
        view.addSubview(poetryView)
        poetryView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(spacing)
            make.trailing.equalToSuperview().inset(spacing)
            make.top.equalTo(collectionView.snp.bottom).offset(24)
            make.height.equalTo(92)
        }
        let tap = UITapGestureRecognizer(target: self, action: #selector(handlePoetryButton))
        poetryView.isUserInteractionEnabled = true
        poetryView.addGestureRecognizer(tap)
        
        poetryButton = UIButton()
        view.addSubview(poetryButton)
        poetryButton.snp.makeConstraints { (make) in
            make.edges.equalTo(poetryView)
        }
        poetryButton.setTitle("选择诗词", for: .normal)
        poetryButton.setTitleColor(Theme.textColor.darkGray, for: .normal)
        poetryButton.titleLabel?.font = Theme.font.text.withSize(16)
        poetryButton.addTarget(self, action: #selector(handlePoetryButton), for: .touchUpInside)
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        view.bringSubview(toFront: navigationBar)
    }
    
    @objc func handleBackButton() {
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func handleDoneButton() {
        let content = textView.text ?? ""
        if content != "" || !imageUrls.isEmpty {
            createPost(content, images: imageUrls, poetry: poetry)
        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    @objc func handlePoetryButton() {
        let controller = PoetrySelectViewController()
        controller.didSelected = handlePoetrySelected
        present(controller, animated: true, completion: nil)
    }
    
    func handlePoetrySelected(_ data: WikiPoetrySummaryItem) {
        poetryButton.isHidden = true
        WikiService.loadPoetryContent(data).then{ result -> Void in
            self.poetry = result
            self.poetryView.render(data: result)
            self.poetryView.snp.updateConstraints({ (make) in
                make.height.equalTo(self.poetryView.frame.height)
            })
        }
    }
    
    func createPost(_ content: String, images: [URL], poetry: WikiPoetryContent?) {
        guard let user = AuthServive.user else {
            return
        }
        view.toggleSpinView(spinView, visible: true)
        _ = PostService.createPost(uid: user.id, content: content, images: images, poetry: poetry).then{ response -> Void in
            self.view.toggleSpinView(self.spinView, visible: false)
            if response["status"].boolValue {
                self.dismiss(animated: true, completion: nil)
            } else {
                self.displayToast(message: "保存失败")
            }
            }.catch{ error in
                self.view.toggleSpinView(self.spinView, visible: false)
                self.displayToast(message: "保存失败")
        }
    }
    
    func presentImagePicker() {
        let imagePicker = DKImagePickerController()
        let config = DKImageAssetExporterConfiguration()
        imagePicker.exporter = DKImageAssetExporter(configuration: config)
        imagePicker.didSelectAssets = {(assets: [DKAsset]) in
            self.imageUrls = []
            self.images = assets
            
            imagePicker.exporter?.exportAssetsAsynchronously(assets: assets, completion: { (result) in
                for a in assets {
                    if let url = a.localTemporaryPath {
                        self.imageUrls.append(url)
                    }
                }
                self.collectionView.reloadData()
                self.collectionView.snp.updateConstraints({ (make) in
                    let row = max(ceil(CGFloat(self.imageUrls.count) / 4), 1)
                    make.height.equalTo(self.collectionViewLayout.itemSize.height * row + self.collectionViewLayout.minimumLineSpacing * (row - 1))
                })
            })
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
        contentView.layer.addDashBorder(Theme.color.darkBorder, thickness: 1, dashPattern: [6, 4])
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
