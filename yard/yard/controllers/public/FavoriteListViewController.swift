//
//  FavoriteListViewController.swift
//  yard
//
//  Created by wen on 2018/8/9.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteListViewController: BaseViewController {

    var tabControl: UTabColorControl!
    var modes = ["我的诗单", "关注的诗单"]
    var dataStatus: [Bool] = [false, false]
    var addButton: UIBarButtonItem!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var modeWidth = DeviceInfo.resolution.width
    
    var mineTableView: FavoriteListTableView!
    var focusTableView: FavoriteListTableView!
    
    var mineFavorite: [FavoriteItem] = []
    var focusFavorite: [FavoriteItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }

    func initView() {
        title = "诗单"
        initNavigationBar()
        
        let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
        addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
        addButton.tintColor = Theme.textColor.darkGray
        navigationBar.topItem?.rightBarButtonItem = addButton
        
        tabControl = UTabColorControl()
        tabControl.spacing = 0
        tabControl.itemWidth = view.frame.width / 2
        tabControl.items = modes
        view.addSubview(tabControl)
        tabControl.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.height.equalTo(32)
        }
        tabControl.renderShadow()
        tabControl.setFont(Theme.font.text.withSize(14))
        tabControl.addTarget(self, action: #selector(self.handleSegmentedChange), for: .valueChanged)
        
        mineTableView = FavoriteListTableView()
        view.addSubview(mineTableView)
        mineTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        mineTableView.didSelected = handleDidSelected
        
        focusTableView = FavoriteListTableView()
        view.addSubview(focusTableView)
        focusTableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(tabControl.snp.bottom)
            make.bottom.equalToSuperview()
        }
        focusTableView.isHidden = true
        focusTableView.didSelected = handleDidSelected
        
        view.bringSubview(toFront: tabControl)
    }
    
    func loadData() {
        guard let user = AuthServive.user else {
            return
        }
        if dataStatus[tabControl.selectedIndex] {
            return
        }
        
        if tabControl.selectedIndex == 0 {
            
            _ = MineService.loadPoetryFavoriteList(uid: user.id).then{ result -> Void in
                self.mineFavorite = result
                self.mineTableView.data = result
                self.dataStatus[self.tabControl.selectedIndex] = true
            }
            
        } else {
            
            _ = MineService.loadFollowFavoriteList(uid: user.id).then{ result -> Void in
                self.mineTableView.data = result
                self.dataStatus[self.tabControl.selectedIndex] = true
            }
            
        }
    }
    
    @objc
    func create() {
        let controller = FavoriteEditorViewController()
        controller.didSave = handleDidChange
        present(controller, animated: true, completion: nil)
    }
    
    func handleDidChange(_ data: FavoriteItem, _ isRemove: Bool) {
        if isRemove {
            if let index = mineFavorite.firstIndex(where: { (item) -> Bool in
                return item.id == data.id
            }) {
                mineFavorite.remove(at: index)
            }
        } else {
            if let index = mineFavorite.firstIndex(where: { (item) -> Bool in
                return item.id == data.id
            }) {
                mineFavorite[index] = data
            } else {
                mineFavorite.insert(data, at: 0)
            }
        }
        
        mineTableView.data = mineFavorite
    }
    
    func handleDidSelected(_ favorite: FavoriteItem) {
        let controller = FavoriteDetailViewController()
        controller.didChange = handleDidChange
        controller.favorite = favorite
        navigationController?.pushViewController(controller, animated: true)
    }
    
    @objc
    func handleSegmentedChange() {
        let index = tabControl.selectedIndex
        mineTableView.isHidden = index != 0
        focusTableView.isHidden = index != 1
        loadData()
    }
}
