//
//  Utils.swift
//  huanono
//
//  Created by wen on 2017/1/4.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit

class Utils {
    /**
     弹出框
     - parameter title:   标题
     - parameter message: 消息
     */
    static func alert(_ title: String, message: String, sure: (()->Void)? = nil) {
        if let controller = UIApplication.shared.keyWindow?.rootViewController {
            _ = alert(title, message: message, controller: controller, sure: sure)
        }
    }
    
    /**
     弹出框
     - parameter title:      标题
     - parameter message:    消息
     - parameter controller: controller
     - returns: alert
     */
    static func alert(_ title: String, message: String, controller: UIViewController, sure: (()->Void)? = nil, cancel: (()->Void)? = nil) -> UIAlertController {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let OKAction = UIAlertAction(title: "确定", style: .destructive) {
            action in
            if sure != nil {
                sure!()
            }
        }
        if let ca = cancel {
            let cancelAction = UIAlertAction(title: "取消", style: .default) {
                action in
                ca()
            }
            alertController.addAction(cancelAction)
        }
        
        alertController.addAction(OKAction)
        controller.present(alertController, animated: true, completion: nil)
        return alertController
    }
    
    /**
     定时器
     - parameter interval: 时间间隔，单位秒
     - parameter block:    执行块
     - returns: timer
     */
    static func setTimeout(_ interval: TimeInterval, block:@escaping ()->Void) -> Timer {
        return Timer.scheduledTimer(timeInterval: interval, target: BlockOperation(block: block), selector: #selector(Operation.main), userInfo: nil, repeats: false)
    }
    
    /**
     循环定时器
     - parameter interval: 时间间隔，单位秒
     - parameter block:    执行块
     - returns: timer
     */
    static func setInterval(_ interval: TimeInterval, block:@escaping ()->Void) -> Timer {
        return Timer.scheduledTimer(timeInterval: interval, target: BlockOperation(block: block), selector: #selector(Operation.main), userInfo: nil, repeats: true)
    }
}

extension String {
    func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedStringKey.font: font], context: nil)
        
        return ceil(boundingBox.height)
    }
    
    func width(withConstrainedHeight height: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedStringKey.font: font], context: nil)
        
        return ceil(boundingBox.width)
    }
}
