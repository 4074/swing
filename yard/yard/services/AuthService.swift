//
//  AuthService.swift
//  huanono
//
//  Created by wen on 2016/12/24.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

class AuthServive {
    
    static let urls = [
        "login": "auth/signin",
        "logout": "auth/logout"
    ]
    
    static var user: User?
    
    static func login(username: String, password: String) -> Promise<(User?, String)> {
        let url = urls["login"]!
        let params = [
            "email": username,
            "password": password
        ]
        return Request.post(url, params: params).then { response -> (User?, String) in
            print(response)
            if response["status"].boolValue {
                let data = response["data"]
                let user = User(
                    username: data["username"].stringValue,
                    email: data["email"].stringValue,
                    mobile: data["mobile"].intValue,
                    role: data["role"].intValue,
                    level: data["level"].intValue,
                    token: data["token"].stringValue
                )
                
                return (user, "")
            } else {
                return (nil, response["message"].string ?? "登录失败")
            }
        }
    }
    
    class func logout() {
        if let user = self.user {
            let url = urls["logout"]!
            let params = [
                "username": user.username,
                "token": user.token
            ]
            self.user = nil
            MainService.setting = MainService.defaultSetting
            _ = MainService.setting.save()
            
            _ = Request.post(url, params: params).then{ response -> Void in
                print(response["status"].boolValue ? "logout success" : "logout fail")
            }
        }
    }
}
