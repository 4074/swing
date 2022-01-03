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
import JXPhotoBrowser
import ZLPhotoBrowser

class EditorViewController: BaseViewController {
    
    var closeButton: UIBarButtonItem!
    var doneButton: UIBarButtonItem!
    var poetryButton: UIButton!
    
    var textView: UITextView!
    var barView: UIView!
    
    var collectionView: TouchThroughCollectionView!
    var collectionViewLayout: UICollectionViewFlowLayout!
    
    var poetryView: PostPoetryView!
    
    var imageUrls = [URL]()
    var images = [UIImage]()
    var imageSizes = [CGSize]()
    var imageMaximum: Int = 9
    var poetry: WikiPoetryContent?
    
    var spacing: CGFloat = 24
    
    var didCreate: ((PostItem) -> Void)?
    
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
        view.backgroundColor = Theme.color.content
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
        textView.backgroundColor = .clear
        textView.setTextColor(Theme.textColor.b1)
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
        collectionView.backgroundColor = .clear
        
        poetryView = PostPoetryView()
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
        poetryButton.setTitleColor(Theme.textColor.b2, for: .normal)
        poetryButton.titleLabel?.font = Theme.font.text.withSize(16)
        poetryButton.addTarget(self, action: #selector(handlePoetryButton), for: .touchUpInside)
        
        view.addLoadingView().snp.remakeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        
        view.bringSubviewToFront(navigationBar)
    }
    
    @objc func handleBackButton() {
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func handleDoneButton() {
        let content = textView.text ?? ""
        if content != "" || !images.isEmpty {
            createPost(content, images: imageUrls, poetry: poetry)
        } else {
            toast(message: "说点什么吧...", type: .warn)
//            self.dismiss(animated: true, completion: nil)
        }
    }
    
    @objc func handlePoetryButton() {
        let controller = PoetrySelectViewController()
        controller.didSelected = handlePoetrySelected
        present(controller, animated: true, completion: nil)
    }
    
    func handlePoetrySelected(_ data: WikiPoetrySummaryItem) {
        poetryButton.isHidden = true
        WikiService.loadPoetryContent(data).map{ result -> Void in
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
        
        view.showLoadingView()
        _ = PostService.createPost(uid: user.id, content: content, images: images, imageSizes: imageSizes, poetry: poetry).map{ result -> Void in
            self.uploadImage(id: result.id, images: self.images)
        }.catch{ error in
            self.view.hideLoadingView()
            self.toast(error: error)
        }
    }
    
    func uploadImage(id: Int, images: [UIImage]) {
        DispatchQueue(label: "name.4074.poetry.editor.image.upload").async {
            var files = [RequestUploadFileItem]()
            for image in images {
                files.append(
                    RequestUploadFileItem.fromImage(image: image)
                )
            }
            
            // upload
            DispatchQueue.main.async {
                PostService.uploadImage(id: id, images: files).map{ result -> Void in
                    self.didCreate?(result)
                    self.dismiss(animated: true, completion: nil)
                    }.catch{ error in
                        self.toast(error: error)
                    }.finally {
                        self.view.hideLoadingView()
                }
            }
        }
    }
    
    func presentImagePicker() {
        let ps = ZLPhotoPreviewSheet()
        ps.selectImageBlock = { [self] (images, assets, isOriginal) in
            for image in images {
                self.images.append(image)
                self.imageSizes.append(image.size)
           }
           self.collectionView.reloadData()
           self.collectionView.snp.updateConstraints({ (make) in
               let row = max(ceil(CGFloat(min(self.images.count + 1, 9)) / 3), 1)
               make.height.equalTo(self.collectionViewLayout.itemSize.height * row + self.collectionViewLayout.minimumLineSpacing * (row - 1))
           })
            // TODO: read image url
//            for asset in assets {
//                asset.getURL { url in
//                    if let u = url {
//                        self.imageUrls.append(u)
//                    }
//                }
//            }
        
        }
        ps.showPhotoLibrary(sender: self)
        
//        let imagePicker = DKImagePickerController()
//        imagePicker.navigationBar.setBackgroundImage(UIImage(), for: .default)
//        imagePicker.navigationBar.shadowImage = UIImage()
//        imagePicker.view.backgroundColor = .white
//        let config = DKImageAssetExporterConfiguration()
//        imagePicker.maxSelectableCount = imageMaximum - imageUrls.count
//        imagePicker.exporter = DKImageAssetExporter(configuration: config)
//        imagePicker.didSelectAssets = {(assets: [DKAsset]) in
//            imagePicker.exporter?.exportAssetsAsynchronously(assets: assets, completion: { (result) in
//                for a in assets {
//                    a.fetchOriginalImage(completeBlock: { (image, info) in
//                        if let im = image {
//                            self.images.append(im)
//                            self.imageSizes.append(im.size)
//                        }
//                    })
//                    if let url = a.localTemporaryPath {
//                        self.imageUrls.append(URL(string: url.absoluteString)!)
//                        if self.imageUrls.count >= self.imageMaximum {
//                            break
//                        }
//                    }
//                }
//                self.collectionView.reloadData()
//                self.collectionView.snp.updateConstraints({ (make) in
//                    let row = max(ceil(CGFloat(min(self.imageUrls.count + 1, 9)) / 3), 1)
//                    make.height.equalTo(self.collectionViewLayout.itemSize.height * row + self.collectionViewLayout.minimumLineSpacing * (row - 1))
//                })
//            })
//        }
//        self.present(imagePicker, animated: true, completion: nil)
    }
    
    func presentImageBrowser(index: Int) {
        let dataSource = JXLocalDataSource(numberOfItems: {
            return self.images.count
        }, localImage: { index -> UIImage? in
            return self.images[index]
        })
        
        let trans = JXPhotoBrowserZoomTransitioning { (browser, index, view) -> CGRect? in
            let indexPath = IndexPath(item: index, section: 0)
            guard let cell = self.collectionView.cellForItem(at: indexPath) as? EditorCollectionViewImageCell else {
                return nil
            }
            let r = JXPhotoBrowserZoomTransitioning.resRect(oriRes: cell.imageView!, to: view)
            return CGRect(x: r.minX, y: r.minY, width: r.width, height: r.width)
        }
        
        dataSource.registerCell(for: collectionView)
        let browser = JXPhotoBrowser(dataSource: dataSource, delegate: JXNumberPageControlDelegate(), transDelegate: trans)
        browser.show(pageIndex: index)
    }
}

extension EditorViewController: UITextViewDelegate {
}

extension EditorViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count + (images.count >= imageMaximum ? 0 : 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row < images.count {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! EditorCollectionViewImageCell
            cell.imageView.frame = CGRect(origin: .zero, size: self.collectionViewLayout.itemSize)
            cell.imageView.image = images[indexPath.row]
//            cell.imageView.hnk_setImageFromURL(imageUrls[indexPath.row])
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Empty", for: indexPath) as! EditorCollectionViewEmptyCell
            
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == images.count {
            presentImagePicker()
        } else {
            presentImageBrowser(index: indexPath.row)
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
        imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.masksToBounds = true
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
        contentView.layer.addDashBorder(Theme.color.separator.dark, thickness: 1, dashPattern: [6, 4])
        addLabel = UILabel()
        self.addSubview(addLabel)
        addLabel.snp.makeConstraints { (make) in
            make.center.equalToSuperview()
        }
        addLabel.textColor = Theme.color.separator.dark
        addLabel.font = UIFont.ionicon(of: 48)
        addLabel.text = String.ionicon(with: .iosAdd)
    }
}
