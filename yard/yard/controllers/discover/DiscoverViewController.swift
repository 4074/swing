//
//  DiscoverViewController.swift
//  yard
//
//  Created by wen on 2018/3/2.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverViewController: UIViewController, UIGestureRecognizerDelegate {
    
    var navigationBar: UINavigationBar!
    var tableView: UITableView!
    var dataSource = [DiscoverApplication]()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        
        initView()
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if(navigationController!.viewControllers.count > 1){
            return true
        }
        return false
    }
    
    func initView() {
        
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "发现")
        
        dataSource = [
            DiscoverApplication(key: "head", name: "藏头诗"),
            DiscoverApplication(key: "pickup", name: "诗词消消看"),
            DiscoverApplication(key: "exam", name: "诗词大会")
        ]
        
        tableView = UITableView()
        tableView.backgroundColor = Theme.color.grayBackground
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none
        tableView.register(DiscoverTableViewApplicationCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    func goNext(app: DiscoverApplication) {
        switch app.key {
        case "head":
            let controller = DiscoverHeadPoetryViewController()
            controller.application = app
            navigationController?.pushViewController(controller, animated: true)
        case "pickup":
            let controller = DiscoverPickupListViewController()
            navigationController?.pushViewController(controller, animated: true)
        default:
            return
        }
    }
}

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! DiscoverTableViewApplicationCell
        let app = dataSource[indexPath.row]
        
        cell.dataSource = app
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let app = dataSource[indexPath.row]
        
        tableView.deselectRow(at: indexPath, animated: true)
        goNext(app: app)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 12
    }
}

class DiscoverTableViewApplicationCell: UITableViewCell {
    
    var wrapView: UIView!
    var iconLabel: UILabel!
    var titleLabel: UILabel!
//    var arrowLabel: UILabel!
    
    var dataSource: DiscoverApplication! {
        didSet {
            renderView(dataSource)
        }
    }
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        
//        contentView.backgroundColor = Theme.color.grayBackground
        
        wrapView = UIView()
        contentView.addSubview(wrapView)
        wrapView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()//.inset(6)
            make.trailing.equalToSuperview()//.inset(6)
            make.top.equalToSuperview()//.inset(12)
            make.bottom.equalToSuperview()
        }
//        wrapView.layer.backgroundColor = Theme.color.white.cgColor
//        wrapView.layer.shadowColor = Theme.color.darkBorder.cgColor
//        wrapView.layer.shadowRadius = 8
//        wrapView.layer.shadowOpacity = 0.4
//        wrapView.layer.roundCornersWithShadow(radius: 2)
        
        iconLabel = UILabel()
        wrapView.addSubview(iconLabel)
        iconLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(32)
            make.height.equalTo(32)
        }
        iconLabel.font = UIFont.ionicon(of: 20)
        iconLabel.textColor = Theme.textColor.white
        iconLabel.textAlignment = .center
        iconLabel.layer.cornerRadius = 16
        iconLabel.layer.masksToBounds = true
        
        titleLabel = UILabel()
        wrapView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(iconLabel)
            make.leading.equalTo(iconLabel.snp.trailing).offset(4)
        }
        titleLabel.setFont(Theme.font.text.withSize(16))
        titleLabel.setTextColor(Theme.textColor.black)
        
//        arrowLabel = UILabel()
//        contentView.addSubview(arrowLabel)
//        arrowLabel.snp.makeConstraints { (make) in
//            make.centerY.equalToSuperview()
//            make.trailing.equalToSuperview().inset(16)
//        }
//        arrowLabel.font = UIFont.ionicon(of: 22)
//        arrowLabel.textColor = Theme.textColor.gray
//        arrowLabel.textAlignment = .right
//        arrowLabel.text = String.ionicon(with: .iosArrowRight)
    }
    
    func renderView(_ app: DiscoverApplication) {
        titleLabel.text = app.name
        
        switch app.key {
        case "head":
            iconLabel.layer.backgroundColor = Theme.color.yixinList.green.light.cgColor
            iconLabel.text = String.ionicon(with: .iosList)
            iconLabel.textColor = Theme.color.yixinList.green.dark
        case "pickup":
            iconLabel.layer.backgroundColor = Theme.color.yixinList.red.light.cgColor
            iconLabel.text = String.ionicon(with: .iosBookmarks)
            iconLabel.textColor = Theme.color.yixinList.red.dark
        case "exam":
            iconLabel.layer.backgroundColor = Theme.color.yixinList.blue.light.cgColor
            iconLabel.text = String.ionicon(with: .iosCompose)
            iconLabel.textColor = Theme.color.yixinList.blue.dark
        default:
            break
        }
    }
}





