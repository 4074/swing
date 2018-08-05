//
//  Utils.swift
//  huanono
//
//  Created by wen on 2017/1/4.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit
import SwiftyJSON
import SwiftDate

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
    
    static func getStringFromJSON(source: JSON) -> [String] {
        var result = [String]()
        for (_, item) in source {
            if let s = item.string {
                result.append(s)
            }
        }
        return result
    }
    
    static func getTimestamp() -> Int {
       return Int(ceil(Date().timeIntervalSince1970 * 1000))
    }
    
    static func getDateTextSinceNow(time: Int) -> String {
        let now = DateInRegion(Date())
        let date = DateInRegion(Date(milliseconds: time))
        var result = ""
        
        let diff = now.timeIntervalSince(date)
        
        if diff < 60 {
            result = "刚刚"
        } else if diff < 3600 {
            result = "\(Int(diff/60))分钟前"
        } else if diff < 10800 {
            result = "\(Int(diff/3600))小时前"
        } else if date.year != now.year {
            result = date.toString(.custom("yy年M月d日 HH:mm"))
        } else if date.month != date.month {
            result = date.toString(.custom("M月d日 HH:mm"))
        } else if date.day != date.day {
            result = date.toString(.custom("M月d日 HH:mm"))
        } else {
            result = date.toString(.custom("HH:mm"))
        }
        
        return result
    }
}

class TableViewSeparatorCell: UITableViewCell {
    var hasTopSeparator = true
    var hasBottomSeparator = true
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        for sub in self.subviews {
            if sub.description.hasPrefix("<_UITableViewCellSeparatorView")
                && sub.frame.origin.y == 0 {
                sub.isHidden = !hasTopSeparator
            }
            if sub.description.hasPrefix("<_UITableViewCellSeparatorView")
                && sub.frame.origin.y > 0 {
                sub.isHidden = !hasBottomSeparator
            }
        }
    }
}

public class TouchThroughScrollView: UIScrollView {
    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.next?.touchesBegan(touches, with: event)
        super.touchesBegan(touches, with: event)
    }
}

public class TouchThroughTableView: UITableView {
    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.next?.touchesBegan(touches, with: event)
        super.touchesBegan(touches, with: event)
    }
    
//    override public func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
//        self.next?.touchesMoved(touches, with: event)
//        super.touchesMoved(touches, with: event)
//    }
//    
//    override public func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
//        self.next?.touchesEnded(touches, with: event)
//        super.touchesEnded(touches, with: event)
//    }
//    
//    override public func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
//        self.next?.touchesCancelled(touches, with: event)
//        super.touchesCancelled(touches, with: event)
//    }
}

extension UIColor {
    func change(ratio: CGFloat) -> UIColor {
        var s_red: CGFloat = 0, s_green: CGFloat = 0, s_blue: CGFloat = 0, s_alpha: CGFloat = 0
        self.getRed(&s_red, green: &s_green, blue: &s_blue, alpha: &s_alpha)
        
        let red = (1 + ratio) * s_red
        let green = (1 + ratio) * s_green
        let blue = (1 + ratio) * s_blue
        let alpha = (1 + ratio) * s_alpha
        
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}


extension String {
    public func height(width: CGFloat, attributes: [NSAttributedStringKey: Any]) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
        
        return ceil(boundingBox.height)
    }
}

extension UITextView {
    public func getTextContainer() -> UIView? {
        for subview in subviews {
            let stringFromClass = NSStringFromClass(subview.classForCoder)
            if stringFromClass.contains("BarBackground") {
                subview.frame = self.bounds
            } else if stringFromClass.contains("UITextContainerView") {
                return subview
            }
        }
        return nil
    }
}




