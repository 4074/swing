//
//  NotifyService.swift
//  yard
//
//  Created by wen on 2018/10/3.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

fileprivate enum urls: String {
    case notify = "mine/notify"
    case readNotify = "mine/read-notify"
}

class NotifyService {
    
    static func loadNotify(uid: Int) -> Promise<(notify: [Notify], chat: Int)> {
        let url = urls.notify.rawValue
        return Request.post(url, params: ["uid": uid]).map{ result -> (notify: [Notify], chat: Int) in
            var list = [Notify]()
            for (_, item) in result["notify"] {
                list.append(Notify.parse(json: item))
            }
            return (list, result["chat"].intValue)
        }
    }
    
    static func readNotify(uid: Int, ids: [Int]) -> Promise<Bool> {
        let url = urls.readNotify.rawValue
        return Request.post(url, params: ["uid": uid, "ids": ids]).map{ result -> Bool in
            return true
        }
    }
    
    static func getAttributedText(data: Notify) -> NSMutableAttributedString {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = 4
        style.alignment = .justified
        
        if data.targetType == "post" {
            var senderArr = [String]()
            for sender in data.senders {
                senderArr.append(sender.username)
                if senderArr.count >= 2 {
                    break
                }
            }
            let senderText = senderArr.joined(separator: "、")
            
            var actionText = (data.action == "like" ? "喜欢" : "评论") + "了你的动态"
            if data.senders.count > 2 {
                actionText = "等\(data.senders.count)人" + actionText
            }
            
            let text = NSMutableAttributedString(string: senderText + " " + actionText, attributes: [NSAttributedString.Key.paragraphStyle: style])
            text.addAttributes([NSAttributedString.Key.foregroundColor: Theme.textColor.black], range: NSRange(location: 0, length: senderText.count))
            
            return text
        } else if data.targetType == "user" {
            if data.action == "follow" {

                let senderText = data.senders[0].username
                let actionText = "关注了你"
                
                let text = NSMutableAttributedString(string: senderText + " " + actionText, attributes: [NSAttributedString.Key.paragraphStyle: style])
                text.addAttributes([NSAttributedString.Key.foregroundColor: Theme.textColor.black], range: NSRange(location: 0, length: senderText.count))
                
                return text
            }
        }
        
        return NSMutableAttributedString(string: "")
    }
}

