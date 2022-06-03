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
import Regex
import CommonCrypto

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
    @discardableResult
    static func alert(_ title: String, message: String?, controller: UIViewController, sure: (()->Void)? = nil, cancel: (()->Void)? = nil, text: (done: String, cancel: String) = ("确定", "取消"), style: UIAlertController.Style = .actionSheet) -> UIAlertController {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: style)
        
        let OKAction = UIAlertAction(title: text.done, style: .destructive) {
            action in
            if sure != nil {
                sure!()
            }
        }
        if let ca = cancel {
            let cancelAction = UIAlertAction(title: text.cancel, style: .cancel) {
                action in
                ca()
            }
            alertController.view.tintColor = UIView().tintColor
            alertController.addAction(cancelAction)
        }
        
        alertController.addAction(OKAction)
        controller.present(alertController, animated: true, completion: nil)
        return alertController
    }
    
    @discardableResult
    static func alert(controller: UIViewController, sure: [(text: String, fn: (()->Void))], cancel: (text: String, fn: (()->Void)?) = ("取消", nil)) -> UIAlertController {
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        for item in sure {
            let OKAction = UIAlertAction(title: item.text, style: .default) {
                action in
                item.fn()
            }
            alertController.addAction(OKAction)
        }
        
        let cancelAction = UIAlertAction(title: cancel.text, style: .cancel) {
            action in
            cancel.fn?()
        }
        alertController.view.tintColor = UIView().tintColor
        alertController.addAction(cancelAction)
        
        controller.present(alertController, animated: true, completion: nil)
        
        return alertController
    }
    
    /**
     定时器
     - parameter interval: 时间间隔，单位秒
     - parameter block:    执行块
     - returns: timer
     */
    @discardableResult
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
    
    static func getDateTextSinceNow(time: Int, withTime: Bool = true) -> String {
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
        } else if diff > 3600 * 24 * 30 * 2 {
            result = date.toString(.custom(withTime ? "yy年M月d日 HH:mm" : "yy年M月d日"))
        } else if date.month != now.month {
            result = date.toString(.custom(withTime ? "M月d日 HH:mm" : "M月d日"))
        } else if date.day != now.day {
            result = date.toString(.custom(withTime ? "M月d日 HH:mm" : "M月d日"))
        } else {
            result = date.toString(.custom("HH:mm"))
        }
        
        return result
    }
    
    static func getDateText(time: Int, format: String = "yyyy/M/d") -> String {
        let date = DateInRegion(Date(milliseconds: time))
        return date.toString(.custom(format))
    }
    
    static func getChatDateTextSinceNow(time: Int) -> String {
        let now = DateInRegion(Date())
        let date = DateInRegion(Date(milliseconds: time))
        var result = ""

        if date.year != now.year {
            result = date.toString(.custom("yy年M月d日 HH:mm"))
        } else if date.month != now.month {
            result = date.toString(.custom("M月d日 HH:mm"))
        } else if date.day != now.day {
            result = date.toString(.custom("M月d日 HH:mm"))
        } else {
            result = date.toString(.custom("HH:mm"))
        }
        
        return result
    }
    
    static func getDecade(birthday: String) -> String {
        if birthday.count == 10 {
            let year = String(birthday[birthday.index(birthday.startIndex, offsetBy: 2)..<birthday.index(birthday.startIndex, offsetBy: 4)])
            if let int = Int(year) {
                return String((int/5) * 5) + "后"
            }
        }
        return ""
    }
    
    static func isMobile(_ mobile: String) -> Bool {
        return Regex("^\\d{11}$").matches(mobile)
    }
    
    static func getTopController() -> UIViewController? {
        let keyWindow = UIApplication.shared.windows.filter {$0.isKeyWindow}.first
        if var topController = keyWindow?.rootViewController {
            while let presentedViewController = topController.presentedViewController {
                topController = presentedViewController
            }
            return topController
        }
        return nil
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

extension String {
    func md5() -> String {
        let messageData = self.data(using:.utf8)!
        var digestData = Data(count: Int(CC_MD5_DIGEST_LENGTH))
        
        _ = digestData.withUnsafeMutableBytes {digestBytes in
            messageData.withUnsafeBytes {messageBytes in
                CC_MD5(messageBytes, CC_LONG(messageData.count), digestBytes)
            }
        }
        
        return digestData.map { String(format: "%02hhx", $0) }.joined()
    }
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
    public func height(width: CGFloat, attributes: [NSAttributedString.Key: Any], maxHeight: CGFloat = 4000) -> CGFloat {
        let constraintRect = CGSize(width: width, height: maxHeight)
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

enum WidthType {
    case small(minValue: CGFloat, maxValue: CGFloat)
    case middle(minValue: CGFloat, maxValue: CGFloat)
    case large(minValue: CGFloat, maxValue: CGFloat)
    case giant(minValue: CGFloat, maxValue: CGFloat)
    
    init(minV: CGFloat, maxV: CGFloat) {
        switch maxV {
        case 0..<1664:
            self = .small(minValue: minV, maxValue: maxV)
        case 1664..<4990:
            self = .middle(minValue: minV, maxValue: maxV)
        case 4990..<10240:
            self = .large(minValue: minV, maxValue: maxV)
        default:
            self = .giant(minValue: minV, maxValue: maxV)
        }
    }
    
    var size: (minV: CGFloat, maxV: CGFloat, size: CGFloat) {
        switch self {
        case .small(let minV, let maxV):
            return (minV: minV, maxV: maxV, size: max(60, minV * maxV / pow(1664, 2) * 150))
        case .middle(let minV, let maxV):
            let a = (minV / 2) * (maxV / 2)
            let b: CGFloat = pow(4990 / 2, 2)
            let c = a / b * 300
            let d = max(60, c)
            return (minV/2, maxV/2, d)
        case .large(let minV, let maxV):
            let a = (minV / 4) * (maxV / 4)
            let b: CGFloat = pow(10240 / 4, 2)
            let c = a / b * 300
            let d = max(100, c)
            return (minV: minV / 4, maxV: maxV / 4, size: d)
        case .giant(let minV, let maxV):
            let multiple = ((maxV / 1280) == 0) ? 1 : (maxV / 1280)
            return (minV: minV / multiple, maxV: maxV / multiple, size: max(100, ((minV / multiple) * (maxV / multiple)) / pow(2560, 2) * 300))
        }
    }
}

enum SizeType {
    case square(minValue: CGFloat, maxValue: CGFloat)
    case rectangle(minValue: CGFloat, maxValue: CGFloat)
    case other(minValue: CGFloat, maxValue: CGFloat)
    
    init?(size: CGSize) {
        let minV = min(size.width, size.height)
        let maxV = max(size.width, size.height)
        
        let ratio = minV / maxV
        
        if ratio > 0 && ratio <= 0.5 {
            // [1:1 ~ 9:16)
            self = .square(minValue: minV, maxValue: maxV)
        } else if ratio > 0.5 && ratio < 0.5625 {
            // [9:16 ~ 1:2)
            self = .other(minValue: minV, maxValue: maxV)
        } else if ratio >= 0.5625 && ratio <= 1 {
            // [1:2 ~ 1:∞)
            self = .rectangle(minValue: minV, maxValue: maxV)
        } else {
            return nil
        }
    }
    
    var size: (minV: CGFloat, maxV: CGFloat, size: CGFloat) {
        switch self {
        case .square(let minV, let maxV):
            let widthType = WidthType.init(minV: minV, maxV: maxV)
            return widthType.size
        case .rectangle(let minV, let maxV):
            let multiple = ((maxV / 1280) == 0) ? 1 : (maxV / 1280)
            let size = max(100, ((minV / multiple) * (maxV / multiple)) / (1440 * 2560) * 400)
            return (minV: minV / multiple, maxV: maxV / multiple, size: size)
        case .other(let minV, let maxV):
            let ratio = minV / maxV
            let multiple = CGFloat(ceilf(Float(maxV / (1280 / ratio))))
            let size = max(100, ((minV / multiple) * (maxV / multiple)) / (1280 * (1280 / ratio)) * 500)
            return (minV: minV / multiple, maxV: maxV / multiple, size: size)
        }
    }
}

extension UIImage {
    public func compressedImage() -> UIImage {
        if let imgData = self.jpegData(compressionQuality: 1) {
            let imgFileSize = imgData.count
            print("origin file size: \(imgFileSize)")
            
            if let type = SizeType.init(size: self.size) {
                let compressSize = type.size.size
                let resizedImage = resizeTo(size: CGSize(width: type.size.minV, height: type.size.maxV))
                if let data = resizedImage.compressTo(size: compressSize) {
                    print("compressed file size: \(data.count)")
                    return UIImage(data: data) ?? self
                }
            }
        }
        return self
    }
    
    public func compressedData() -> Data? {
        if let imgData = self.jpegData(compressionQuality: 1) {
            let imgFileSize = imgData.count
            print("origin file size: \(imgFileSize)")
            
            if let type = SizeType.init(size: self.size) {
                let compressSize = type.size.size
                let resizedImage = resizeTo(size: CGSize(width: type.size.minV, height: type.size.maxV))
                if let data = resizedImage.compressTo(size: compressSize) {
                    print("compressed file size: \(data.count)")
                    return data
                }
            }
        }
        return nil
    }
    
    public func resizeTo(size: CGSize) -> UIImage {
        let ratio = self.size.height / self.size.width
        var factor: CGFloat = 1.0
        if ratio > 1 {
            factor = size.height / size.width
        } else {
            factor = size.width / size.height
        }
        let toSize = CGSize(width: self.size.width * factor, height: self.size.height * factor)
        
        UIGraphicsBeginImageContext(toSize)
        draw(in: CGRect.init(origin: CGPoint(x: 0, y: 0), size: toSize))
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        
        UIGraphicsEndImageContext()
        
        return image ?? self
    }
    
    public func compressTo(size: CGFloat) -> Data? {
        var compression: CGFloat = 1.0
        let maxCompression: CGFloat = 0.1
        guard var data = self.jpegData(compressionQuality: compression) else {
            return nil
        }
        while CGFloat(data.count) > size && compression > maxCompression {
            compression -= 0.1
            if let temp = self.jpegData(compressionQuality: compression) {
                data = temp
            } else {
                return data
            }
        }
        return data
    }
    
}
