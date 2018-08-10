//
//  FavoriteSelectViewController.swift
//  yard
//
//  Created by wen on 2018/8/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class FavoriteSelectViewController: BaseViewController {

    var doneButton: UIBarButtonItem!
    var createButton: UIButton!
    var tableView: UITableView!
    var indexSelectedCache: [Int] = []
    var indexSelected: [Int] = [] {
        didSet {
            doneButton.tintColor = hasChange() ? Theme.textColor.green : Theme.textColor.lightGray
        }
    }
    
    var pid: String = ""
    var favoriteList: [FavoriteItem] = [] {
        didSet {
            tableView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initView()
        loadFavorite()
    }
    
    func initView() {
        initNavigationBar(title: "我的诗单", withBack: false)
        _ = Shaper.addCloseButton(navigationBar, action: #selector(close))
        doneButton = UIBarButtonItem(title: "完成", style: .plain, target: self, action: #selector(done))
        doneButton.tintColor = Theme.textColor.lightGray
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .normal)
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .selected)
        doneButton.setTitleTextAttributes([NSAttributedStringKey.font : Theme.font.text.withSize(16)], for: .focused)
        navigationBar.topItem?.rightBarButtonItem = doneButton
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.backgroundColor = Theme.color.grayBackground
        
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 60))
        
        createButton = UIButton()
        tableHeaderView.addSubview(createButton)
        createButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().inset(8)
            make.bottom.equalToSuperview().inset(8)
        }
        createButton.setTitle("创建诗单", for: .normal)
        createButton.setTitleColor(Theme.textColor.green, for: .normal)
        createButton.titleLabel?.font = Theme.font.text.withSize(16)
        createButton.backgroundColor = Theme.color.white
        createButton.addTarget(self, action: #selector(create), for: .touchUpInside)
        
        tableView.tableHeaderView = tableHeaderView
        tableView.register(FavoriteSelectTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorColor = Theme.color.grayBorder
    }
    
    func handleCreate(_ data: FavoriteItem, _ isRemove: Bool) {
        favoriteList.insert(data, at: 0)
    }
    
    func hasChange() -> Bool {
        let diff = getSelectedDiffId()
        return !diff.add.isEmpty || !diff.remove.isEmpty
    }
    
    func getSelectedDiffId() -> (add: [Int], remove: [Int]) {
        var add = [Int]()
        var remove = [Int]()
        
        for index in indexSelectedCache {
            if !indexSelected.contains(index) {
                remove.append(favoriteList[index].id)
            }
        }
        
        for index in indexSelected {
            if !indexSelectedCache.contains(index) {
                add.append(favoriteList[index].id)
            }
        }
        
        return (add, remove)
    }
    
    func loadFavorite() {
        guard let user = AuthServive.user else {
            return
        }
        
        MineService.loadPoetryFavoriteList(uid: user.id).then{ result -> Void in
            self.favoriteList = result
            for (index, item) in result.enumerated() {
                if item.pids.contains(self.pid) {
                    self.indexSelectedCache.append(index)
                }
            }
            
            self.indexSelected = self.indexSelectedCache
        }
    }
    
    @objc
    func create() {
        let controller = FavoriteEditorViewController()
        controller.didSave = handleCreate
        present(controller, animated: true, completion: nil)
    }
    
    @objc
    func done() {
        let diff = getSelectedDiffId()
        if pid.isEmpty || (diff.add.isEmpty && diff.remove.isEmpty) {
            return
        }
        
        _ = MineService.setFavoritePoetry(pid: pid, addIds: diff.add, removeIds: diff.remove)
        
        close()
    }
    
    @objc
    func close() {
        self.dismiss(animated: true, completion: nil)
    }
}

extension FavoriteSelectViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return favoriteList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! FavoriteSelectTableViewCell
        let item = favoriteList[indexPath.row]
        
        cell.renderView(data: item, selected: indexSelected.contains(indexPath.row))
        
        if indexPath.row == favoriteList.count - 1 {
            cell.hasBottomSeparator = false
        } else {
            cell.hasBottomSeparator = true
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let index = indexSelected.firstIndex(where: { (i) -> Bool in
            return i == indexPath.row
        }) {
            indexSelected.remove(at: index)
        } else {
            indexSelected.append(indexPath.row)
        }
        tableView.reloadData()
    }
}

class FavoriteSelectTableViewCell: TableViewSeparatorCell {
    
    var nameLabel: UILabel!
    var countLabel: UILabel!
    var lockLabel: UILabel!
    var selectLabel: UILabel!
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        selectedBackgroundView = UIView()
        selectedBackgroundView?.backgroundColor = Theme.color.grayBackgroundCellSelected
        
        nameLabel = UILabel()
        contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview().offset(-10)
        }
        nameLabel.font = Theme.font.text.withSize(16)
        nameLabel.textColor = Theme.textColor.black
        
        lockLabel = UILabel()
        contentView.addSubview(lockLabel)
        lockLabel.snp.makeConstraints { (make) in
            make.centerY.equalTo(nameLabel)
            make.leading.equalTo(nameLabel.snp.trailing).offset(8)
        }
        lockLabel.font = UIFont.ionicon(of: 14)
        lockLabel.textColor = Theme.textColor.lightGray
        lockLabel.text = String.ionicon(with: .iosLock)
        
        countLabel = UILabel()
        contentView.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.leading.equalTo(nameLabel)
            make.centerY.equalToSuperview().offset(10)
        }
        countLabel.font = Theme.font.text.withSize(12)
        countLabel.textColor = Theme.textColor.lightGray
        
        selectLabel = UILabel()
        contentView.addSubview(selectLabel)
        selectLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(16)
        }
        selectLabel.font = UIFont.ionicon(of: 20)
        selectLabel.textColor = Theme.textColor.lightGray
        selectLabel.text = String.ionicon(with: .iosCheckmarkCircle)
    }
    
    func renderView(data: FavoriteItem, selected: Bool) {
        nameLabel.text = data.name
        countLabel.text = "\(data.pids.count) 首诗词"
        lockLabel.isHidden = !data.privacy
        selectLabel.textColor = selected ? Theme.textColor.green : Theme.textColor.extraLightGray
    }
}
