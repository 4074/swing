//
//  StatusView.swift
//  yard
//
//  Created by wen on 2019/1/19.
//  Copyright © 2019 wenfeng. All rights reserved.
//

import Foundation

import URefresher

class LoadingView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    var animator: URefresherArticleAnimator!
    
    func initView() {
        self.isHidden = true
        
        animator = Shaper.createRefresherAnimator()
        
        addSubview(animator)
        animator.snp.makeConstraints { make -> Void in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview().multipliedBy(0.7)
            make.height.equalTo(animator.frame.height)
        }
        animator.wrap.snp.makeConstraints { make -> Void in
            make.center.equalToSuperview()
            make.width.equalTo(animator.wrap.frame.width)
            make.height.equalTo(animator.wrap.frame.height)
        }
        
        renderWithTheme()
    }
    
    func renderWithTheme() {
        backgroundColor = Theme.color.content.withAlphaComponent(0.96)
    }
    
    func toggle(_ isShow: Bool, duration: Double = 0.2) {
        
        if self.isHidden == !isShow {
            return
        }
        
        if isShow {
            
            isHidden = !isShow
            animator.startAnimating()
            
            if duration > 0 {
                layer.opacity = 0
                UIView.animate(withDuration: duration, animations: {
                    self.layer.opacity = 1
                }, completion: { _ -> Void in
                })
            }
            
        } else {
            if duration > 0 {
                UIView.animate(withDuration: duration, animations: {
                    self.layer.opacity = 0
                }, completion: { _ -> Void in
                    self.isHidden = !isShow
                    self.layer.opacity = 1
                    self.animator.stopAnimating()
                })
            } else {
                self.isHidden = !isShow
                self.animator.stopAnimating()
            }
        }
    }
}


private let loadingViewTag: Int = 1887

extension UIView {
    
    func subviewWithTag(_ tag: Int) -> UIView? {
        for sub in subviews {
            if sub.tag == tag {
                return sub
            }
        }
        return nil
    }
    
    var loadingView: LoadingView? {
        get {
            return getWrapView().subviewWithTag(loadingViewTag) as? LoadingView
        }
    }
    
    func getWrapView() -> UIView {
        if let _ = self as? UITableView {
            return self.superview!
        } else if let _ = self as? UICollectionView {
            return self.superview!
        }
        return self
    }
    
    @discardableResult
    func addLoadingView(cover: UIView? = nil) -> LoadingView {
        if let l = loadingView {
            return l
        }
        
        let widget = LoadingView()
        let parent = getWrapView()
        
        let cover: UIView = cover ?? self
        
        parent.addSubview(widget)
        widget.snp.makeConstraints { (make) in
            make.edges.equalTo(cover)
            if parent != self {
                make.center.equalTo(cover)
            }
        }
        
        widget.tag = loadingViewTag
        return widget
    }
    
    func showLoadingView(cover: UIView? = nil) {
        var duration = 0.2
        if let e = uerrorView, !e.isHidden {
            duration = 0
        }
        
        if let widget = loadingView {
            bringSubview(toFront: widget)
            widget.toggle(true, duration: duration)
        } else {
            let widget = addLoadingView(cover: cover)
            widget.toggle(true, duration: duration)
        }
        hideErrorView()
    }
    
    func hideLoadingView(duration: Double = 0.3) {
        if let widget = loadingView {
            widget.toggle(false, duration: duration)
        }
    }
    
    func hideLoadingViewQuick() {
        hideLoadingView(duration: 0.2)
    }
}


private let errorViewTag: Int = 1888
extension UIView {
    
    var uerrorView: ErrorView? {
        get {
            return getWrapView().subviewWithTag(errorViewTag) as? ErrorView
        }
    }
    
    @discardableResult
    func addErrorView(cover: UIView? = nil) -> ErrorView {
        if let v = uerrorView {
            return v
        }
        
        let v = ErrorView()
        let parent = getWrapView()
        
        parent.addSubview(v)
        let cover: UIView = cover ?? self
        v.snp.makeConstraints { (make) in
            make.edges.equalTo(cover)
            if self != parent {
                make.center.equalTo(cover)
            }
        }
        
        v.tag = errorViewTag
        return v
    }
    
    func showErrorView(
        error: Error,
        retry: (()->())? = nil,
        controller: BaseViewController? = nil
        ) {
        let error = UError(error: error)
        
        if let c = controller {
            c.toast(error: error)
            return
        }
        
        showErrorView(error: error, retry: retry)
    }
    
    
    func showEmptyView(message: String? = nil) {
        let error = UError(type: .empty, message: message)
        showErrorView(error: error)
    }
    
    func showForbiddenView(message: String? = nil, tapToHide: Bool = true) {
        let error = UError(type: .forbidden, message: message)
        showErrorView(error: error, retry: nil, tapToHide: tapToHide)
    }
    
    private func showErrorView(error: UError, retry: (()->())? = nil, tapToHide: Bool = false) {
        if let v = uerrorView {
            bringSubview(toFront: v)
            v.show(error: error, retry: retry, tapToHide: tapToHide)
        } else {
            let v = addErrorView()
            v.show(error: error, retry: retry, tapToHide: tapToHide)
        }
    }
    
    func showErrorViewMini(type: UErrorType, message: String? = nil) {
        let error = UError(type: .empty, message: message)
        if let v = uerrorView {
            bringSubview(toFront: v)
            v.showMini(error: error)
        } else {
            let v = addErrorView()
            v.showMini(error: error)
        }
    }
    
    func showErrorViewMini(error: Error) {
        let error = UError(error: error)
        if let v = uerrorView {
            bringSubview(toFront: v)
            v.showMini(error: error)
        } else {
            let v = addErrorView()
            v.showMini(error: error)
        }
    }
    
    func hideErrorView() {
        uerrorView?.hide()
    }
}

class ErrorView: UIView {
    
    var plate: UIImageView!
    var label: UILabel!
    var button: UIButton!
    
    var retryAction: (()->())? = nil
    var tapToHide: Bool = false
    var error: UError?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        plate = UIImageView()
        addSubview(plate)
        plate.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview().multipliedBy(0.6)
            make.height.equalTo((DeviceInfo.resolution.width / 375) * 220)
        }
        
        label = UILabel()
        addSubview(label)
        label.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(plate.snp.bottom)
        }
        label.font = Theme.font.text.withSize(14)
        
        button = UIButton()
        addSubview(button)
        button.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(label.snp.bottom).offset(12)
            make.width.equalTo(72)
            make.height.equalTo(30)
        }
        button.setTitle("重试", for: .normal)
        button.titleLabel?.font = Theme.font.text.withSize(14)
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true
        button.layer.borderWidth = 1
        button.addTarget(self, action: #selector(handleButton), for: .touchUpInside)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleView))
        isUserInteractionEnabled = true
        addGestureRecognizer(tap)
        
        renderWithTheme()
    }
    
    @objc
    private func handleView() {
        if tapToHide {
            hide()
        }
    }
    
    @objc
    private func handleButton() {
        retryAction?()
    }
    
    func renderWithTheme() {
        backgroundColor = Theme.color.content.withAlphaComponent(0.96)
        label.textColor = Theme.textColor.gray
        
        button.setTitleColor(Theme.textColor.tint, for: .normal)
        button.setTitleColor(Theme.textColor.tint.withAlphaComponent(0.9), for: .highlighted)
        button.layer.borderColor = Theme.textColor.tint.cgColor
    }
    
    func show(error: UError, retry: (()->())? = nil, tapToHide: Bool = false) {
        isHidden = false
        self.error = error
        self.tapToHide = tapToHide
        
//        plate.image = ThemeCreator.getImage(name: error.plate)
        label.text = error.message
        
        button.isHidden = retry == nil
        retryAction = retry
    }
    
    func showMini(error: UError) {
        self.error = error
        isHidden = false
        label.snp.remakeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().multipliedBy(0.7)
        }
        plate.isHidden = true
        button.isHidden = true
        
        label.font = Theme.font.text.withSize(12)
        label.text = error.message
    }
    
    func hide() {
        isHidden = true
    }
    
}

struct UError {
    var type: UErrorType
    var plate: String
    var message: String
    
    init(error: Error) {
        let desc = error.localizedDescription
        print(desc)
        
        type = .server
        if desc.lowercased().contains("timed out") {
            type = .timeout
        } else if desc.lowercased().contains("offline") {
            type = .network
        }
        
        message = UError.getMessage(type: type)
        plate = UError.getPlate(type: type)
    }
    
    init(type: UErrorType, message: String? = nil) {
        self.type = type
        self.message = message ?? UError.getMessage(type: type)
        self.plate = UError.getPlate(type: type)
    }
    
    static func getMessage(type: UErrorType) -> String {
        var message = "服务器错误"
        switch type {
        case .server:
            message = "服务器错误"
        case .timeout:
            message = "请求超时"
        case .empty:
            message = "没有数据"
        case .network:
            message = "网络错误"
        case .forbidden:
            message = "没有权限，请联系管理员"
        default:
            break
        }
        
        return message
    }
    
    static func getPlate(type: UErrorType) -> String {
        var image = ""
        switch type {
        case .server, .timeout, .network:
            image = "error_plate_server"
        case .empty:
            image = "error_plate_empty"
        case .forbidden:
            image = "error_plate_forbidden"
        default:
            break
        }
        
        return image
    }
}

enum UErrorType: String {
    case server = "server"
    case timeout = "timeout"
    case empty = "empty"
    case network = "network"
    case forbidden = "forbidden"
    case custom = "custom"
}

class ToastView: UIView {
    var label: UILabel!
    var insets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
    var originY: CGFloat = 0
    var height: CGFloat = 36
    var distance: CGFloat = 32
    var interval: TimeInterval = 0.2
    var duration: TimeInterval = 2
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        originY = frame.minY
        
        isHidden = true
        
        layer.cornerRadius = height / 2
        layer.masksToBounds = true
        layer.opacity = 0
        backgroundColor = UTheme.color.toast
        
        label = UILabel()
        addSubview(label)
        label.font = UTheme.font.text.withSize(14)
        label.snp.makeConstraints { (make) in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().inset(insets.left)
            make.trailing.equalToSuperview().inset(insets.right)
        }
        label.textAlignment = .center
        label.textColor = UTheme.textColor.w1
    }
    
    func render(message: String) {
        let width = message.width(font: label.font) + insets.left + insets.right
        frame = CGRect(x: (superview!.frame.width - width) / 2, y: originY, width: width, height: height)
        
        label.text = message
        
        isHidden = false
        UIView.animate(withDuration: interval) {
            self.layer.opacity = 1
            self.frame = CGRect(x: self.frame.minX, y: self.originY + self.distance, width: self.frame.width, height: self.frame.height)
        }
        
        Utils.setTimeout(duration) {
            UIView.animate(withDuration: self.interval, animations: {
                self.layer.opacity = 0
                self.frame = CGRect(x: self.frame.minX, y: self.originY, width: self.frame.width, height: self.frame.height)
            }, completion: { (_) in
                self.isHidden = true
            })
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
