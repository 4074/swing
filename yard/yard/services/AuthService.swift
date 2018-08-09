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
    
    private static let urls = [
        "login": "auth/signin",
        "logout": "auth/logout"
    ]
    
    static var user: User?
    
    static func login(username: String, password: String) -> Promise<User> {
        let url = urls["login"]!
        let params = [
            "email": username,
            "password": password
        ]
        return Request.post(url, params: params).then { response -> User in
            print(response)
            let user = User(
                id: response["id"].intValue,
                username: response["username"].stringValue,
                avatar: response["avatar"].stringValue,
                email: response["email"].stringValue,
                mobile: response["mobile"].intValue,
                role: response["role"].intValue,
                level: response["level"].intValue,
                token: response["token"].stringValue
            )
            
            return user
        }
    }
    
    static func logout() {
        if let user = self.user {
            let url = urls["logout"]!
            let params = [
                "username": user.username,
                "token": user.token
            ]
            self.user = nil
            User.remove()
            MainService.setting = MainService.defaultSetting
            _ = MainService.setting.save()
            
            _ = Request.post(url, params: params).then{ response -> Void in
                print(response["status"].boolValue ? "logout success" : "logout fail")
            }
        }
    }
    
    static func getUserLite() -> UserLite? {
        guard let user = user else {
            return nil
        }
        
        return UserLite(id: user.id, username: user.username, avatar: user.avatar)
    }
}
