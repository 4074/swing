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
    
    var imageUrls = [URL]()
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
        _ = PostService.createPost(uid: user.id, content: content, images: images, poetry: poetry).then{ result -> Void in
            self.view.toggleSpinView(self.spinView, visible: false)
            self.dismiss(animated: true, completion: nil)
            if let d = self.didCreate {
                d(result)
                self.uploadImage(id: result.id, urls: self.imageUrls)
            }
        }.catch{ error in
            self.view.toggleSpinView(self.spinView, visible: false)
            self.displayToast(message: "保存失败")
        }
    }
    
    func uploadImage(id: Int, urls: [URL]) {
        DispatchQueue(label: "name.4074.poetry.editor.image.upload").async {
            var images = [RequestUploadFileItem]()
            for url in urls {
                do {
                    let d = try Data(contentsOf: url)
                    if let image = UIImage(data: d) {
                        var imageToSave = image
                        // resize image if too large
                        if image.size.width > 1080 || image.size.height > 1080 {
                            imageToSave = image.resize(to: CGSize(width: 1080, height: 1080))
                        }
                        // compress image
                        let size = imageToSave.asData()!.count
//                        if size > 2048000 {
//                            if let data = imageToSave.compressTo(size: 1) {
//                                images.append(
//                                    RequestUploadFileItem(
//                                        fileName: url.lastPathComponent,
//                                        type: "image/jpeg",
//                                        data: data
//                                    )
//                                )
//                            }
//                        } else {
                        let s: CGFloat = size > 2024000 ? (size > 4048000 ? 0.6 : 0.7) : 0.8
                        if let data = UIImageJPEGRepresentation(imageToSave, s) {
                                images.append(
                                    RequestUploadFileItem(
                                        fileName: url.lastPathComponent,
                                        type: "image/jpeg",
                                        data: data
                                    )
                                )
                            }
//                        }
                    }
                } catch {
                    print(error)
                }
            }
            
            // upload
            DispatchQueue.main.async {
                _ = PostService.uploadImage(id: id, images: images)
            }
        }
    }
    
    func presentImagePicker() {
        let imagePicker = DKImagePickerController()
        let config = DKImageAssetExporterConfiguration()
        imagePicker.maxSelectableCount = imageMaximum - imageUrls.count
        imagePicker.exporter = DKImageAssetExporter(configuration: config)
        imagePicker.didSelectAssets = {(assets: [DKAsset]) in
            imagePicker.exporter?.exportAssetsAsynchronously(assets: assets, completion: { (result) in
                for a in assets {
                    if let url = a.localTemporaryPath {
                        self.imageUrls.append(URL(string: url.absoluteString)!)
                        if self.imageUrls.count >= self.imageMaximum {
                            break
                        }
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
    
    func presentImageBrowser(index: Int) {
        let browser = PhotoBrowser()
        let removePlugin = PhotoBrowserRemovePlugin()
        weak var weakBrowser = browser
        removePlugin.didSelected = { index in
            self.imageUrls.remove(at: index)
            self.collectionView.reloadData()
            weakBrowser?.deleteItem(at: index)
        }
        browser.animationType = .scale
        browser.photoBrowserDelegate = self
        browser.plugins.append(NumberPageControlPlugin())
        browser.plugins.append(removePlugin)
        browser.originPageIndex = index
        browser.show(from: self)
    }
}

extension EditorViewController: PhotoBrowserDelegate {
    
    func numberOfPhotos(in photoBrowser: PhotoBrowser) -> Int {
        return imageUrls.count
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, highQualityUrlForIndex index: Int) -> URL? {
        return imageUrls[index]
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, rawUrlForIndex index: Int) -> URL? {
        return nil
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, localImageForIndex index: Int) -> UIImage? {
        return nil
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, thumbnailImageForIndex index: Int) -> UIImage? {
        let cell = collectionView?.cellForItem(at: IndexPath(item: index, section: 0)) as? EditorCollectionViewImageCell
        return cell?.imageView.image
    }
    
    func photoBrowser(_ photoBrowser: PhotoBrowser, thumbnailViewForIndex index: Int) -> UIView? {
        return collectionView?.cellForItem(at: IndexPath(item: index, section: 0))
    }
}

extension EditorViewController: UITextViewDelegate {
}

extension EditorViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return imageUrls.count + (imageUrls.count >= imageMaximum ? 0 : 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row < imageUrls.count {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! EditorCollectionViewImageCell
            cell.imageView.frame = CGRect(origin: .zero, size: self.collectionViewLayout.itemSize)
            cell.imageView.image = nil
            cell.imageView.hnk_setImageFromURL(imageUrls[indexPath.row])
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Empty", for: indexPath) as! EditorCollectionViewEmptyCell
            
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == imageUrls.count {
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
