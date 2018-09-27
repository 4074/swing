//
//  ImageSelectViewController.swift
//  yard
//
//  Created by wen on 2018/9/26.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import PromiseKit

class ImageSelectViewController: BaseViewController {

    var image: UIImage?
    var imageUrl: String?
    var imageView: UIImageView!
    var editButton: UIBarButtonItem!
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var didSave: ((UIImage) -> Promise<String>)?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
    }

    func initView() {
        initNavigationBar()
        navigationBar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.color.white.withAlphaComponent(0.8)]
        backButton?.tintColor = Theme.color.white.withAlphaComponent(0.8)
        navigationBar.barTintColor = .clear
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        
        let editImage = UIImage.init(icon: .ionicons(.iosComposeOutline), size: CGSize(width: 34, height: 34))
        editButton = UIBarButtonItem(image: editImage, style: .plain, target: self, action: #selector(self.handleEdit))
        editButton.tintColor = Theme.color.white.withAlphaComponent(0.8)
        navigationBar.topItem?.rightBarButtonItem = editButton
        
        view.backgroundColor = Theme.color.black
        imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.width))
        view.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(view.frame.width)
        }
        imageView.image = image
        if let s = imageUrl {
            Shaper.setImage(imageView: imageView, url: s)
        }
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
        }
    }

    @objc
    func handleEdit() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        alert.view.tintColor = UIView().tintColor
        alert.addAction(UIAlertAction(title: "从相册选择", style: .default, handler: { (_) in
            let picker = UIImagePickerController()
            picker.sourceType = .photoLibrary
            picker.allowsEditing = true
            picker.delegate = self
            self.present(picker, animated: true, completion: nil)
        }))
        
        alert.addAction(UIAlertAction(title: "拍照", style: .default, handler: { (_) in
            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.allowsEditing = true
            picker.delegate = self
            self.present(picker, animated: true, completion: nil)
        }))
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

extension ImageSelectViewController: UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [String : Any]) {
        self.dismiss(animated: true, completion: nil)
        
        if let image = info[UIImagePickerControllerEditedImage] as? UIImage {
            if let d = didSave {
                view.toggleSpinView(spinView, visible: true)
                d(image).then{ _ -> Void in
                    self.imageView.image = image
                    }.catch { (error) in
                    self.displayToast(message: error.localizedDescription)
                    }.always {
                    self.view.toggleSpinView(self.spinView, visible: false)
                }
            } else {
                imageView.image = image
            }
        }
        
    }
}
