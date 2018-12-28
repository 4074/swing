//
//  ModifyListViewController.swift
//  yard
//
//  Created by wen on 2018/12/25.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class ModifyListViewController: BaseViewController {

    var addButton: UIBarButtonItem!
    var tableView: UITableView!
    var dataSource: [PoetryModify] = [] {
        didSet {
            tableView.tableHeaderView = dataSource.isEmpty ? emptyView : nil
            tableView.reloadData()
        }
    }
    var poetry: WikiPoetrySummaryItem?
    var params: [String: Any] = [:]
    var needRefresh: Bool = false
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    var emptyView: EmptyView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initView()
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if needRefresh {
            needRefresh = false
            loadData(silent: true)
        }
    }
    
    func initView() {
        title = title ?? "勘误记录"
        initNavigationBar()
        
        if poetry != nil {
            let image = UIImage.ionicon(with: .iosAdd, textColor: .black, size: CGSize(width: 36, height: 36))
            addButton = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(create))
            addButton.tintColor = Theme.textColor.green
            navigationBar.topItem?.rightBarButtonItem = addButton
        }
        
        tableView = UITableView()
        view.addSubview(tableView)
        tableView.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalToSuperview()
        }
        tableView.tableFooterView = UIView()
        tableView.separatorColor = Theme.color.grayBorder
        tableView.register(WikiModifyTableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.dataSource = self
        tableView.delegate = self
        
        emptyView = EmptyView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: EmptyView.height))
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.component.snp.makeConstraints { (make) in
            make.edges.equalTo(tableView)
        }
    }

    func loadData(silent: Bool = false) {
        if !silent {
            view.toggleSpinView(spinView, visible: true)
        }
        WikiService.loadModify(params: params).then{ result -> Void in
            self.dataSource = result
            }.catch(execute: { (error) in
            self.dataSource = []
            }).always {
            if !silent {
                self.view.toggleSpinView(self.spinView, visible: false)
            }
        }
    }
    
    @objc
    func create() {
        if let p = poetry {
            let controller = ModifyCreateViewController()
            controller.poetry = p
            needRefresh = true
            present(controller, animated: true, completion: nil)
        }
    }
}

extension ModifyListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! WikiModifyTableViewCell
        
        let item = dataSource[indexPath.row]
        cell.render(data: item)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 64
    }
    
}

class WikiModifyTableViewCell: UITableViewCell {
    
    var contentLabel: UILabel!
    var statusLabel: UILabel!
    var dateLabel: UILabel!
    
    let statusColor: [String: UIColor] = [
        "已采纳": Theme.textColor.success,
        "待商榷": Theme.textColor.error,
        "待处理": Theme.textColor.darkGray
    ]
    
    override init(style: UITableViewCellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        Shaper.setCellSelectedView(self)
        statusLabel = UILabel()
        contentView.addSubview(statusLabel)
        statusLabel.snp.makeConstraints { (make) in
            make.bottom.equalTo(contentView.snp.centerY).offset(-2)
            make.trailing.equalToSuperview().inset(16)
            make.width.equalTo(80)
        }
        statusLabel.font = Theme.font.text.withSize(14)
        statusLabel.textAlignment = .center
        statusLabel.text = "未处理"
        
        dateLabel = UILabel()
        contentView.addSubview(dateLabel)
        dateLabel.snp.makeConstraints { (make) in
            make.centerX.equalTo(statusLabel)
            make.top.equalTo(statusLabel.snp.bottom).offset(8)
        }
        dateLabel.font = UIFont.ionicon(of: 12)
        dateLabel.text = String.ionicon(with: .iosCalendarOutline)
        dateLabel.textColor = Theme.textColor.lightGray
        
        contentLabel = UILabel()
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(16)
            make.trailing.equalTo(statusLabel.snp.leading).offset(-16)
            make.height.equalTo(38)
        }
        contentLabel.font = Theme.font.text.withSize(14)
        contentLabel.textColor = Theme.textColor.black
        contentLabel.numberOfLines = 2
    }
    
    func render(data: PoetryModify) {
        statusLabel.text = data.status
        statusLabel.textColor = statusColor[data.status] ?? Theme.textColor.darkGray
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 4
        style.lineBreakMode = .byTruncatingTail
        contentLabel.attributedText = NSAttributedString(string: data.content, attributes: [NSAttributedStringKey.paragraphStyle: style])
        dateLabel.text = Utils.getDateTextSinceNow(time: data.date, withTime: false)
    }
}
