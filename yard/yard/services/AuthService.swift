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
import CryptoSwift

fileprivate enum urls: String {
    case register = "auth/signup"
    case login = "auth/signin"
    case loginWithSocial = "auth/signinWithSocial"
    case logout = "auth/logout"
    case admin = "auth/admin"
    case forget = "auth/forget"
    case code = "auth/code"
}

class AuthServive {
    static var user: User?
    static var admin: UserLite?
    
    static func login(username: String, password: String) -> Promise<User> {
        let params = [
            "email": username,
            "password": password.md5()
        ]
        return Request.post(urls.login.rawValue, params: params).then { response -> User in
            return User.parse(json: response)
        }
    }
    
    static func loginWithSocial(type: String, data: [String: String]) -> Promise<User> {
        let params: [String: Any] = [
            "type": type,
            "data": data
        ]
        return Request.post(urls.loginWithSocial.rawValue, params: params).then { response -> User in
            return User.parse(json: response)
        }
    }
    
    static func register(mobile: String, code: String) -> Promise<User> {
        let params = [
            "mobile": mobile,
            "code": code
        ]
        return Request.post(urls.register.rawValue, params: params).then { response -> User in
            return User.parse(json: response)
        }
    }
    
    @discardableResult
    static func sendCode(mobile: String, type: String = "") -> Promise<Void> {
        let params = [
            "type": type,
            "mobile": mobile,
        ]
        return Request.post(urls.code.rawValue, params: params).then { response -> Void in
            print(response)
        }
    }
    
    @discardableResult
    static func loadAdmin() -> Promise<Void> {
        return Request.post(urls.admin.rawValue).then{ response -> Void in
            let admin = UserLite.parse(json: response)
            if admin.id > 0 {
                self.admin = admin
            }
        }
    }
    
    static func logout() {
        if let user = self.user {
            let params = [
                "username": user.username,
                "token": user.token
            ]
            
            SocketService.offline()
            
            self.user = nil
            User.remove()
            MainService.setting = MainService.defaultSetting
            _ = MainService.setting.save()
            
            _ = Request.post(urls.logout.rawValue, params: params).then{ response -> Void in
                print(response["status"].boolValue ? "logout success" : "logout fail")
            }
        }
    }
    
    static func forget(email: String) -> Promise<Void> {
        return Request.post(urls.forget.rawValue, params: ["email": email]).then{ response -> Void in }
    }
    
    static func getUserLite() -> UserLite? {
        guard let user = user else {
            return nil
        }
        
        return UserLite(id: user.id, username: user.username, avatar: user.avatar)
    }
    
    static func loadUser() {
        user = User.load()
        refreshUser()
    }
    
    static func getSelfText(u: User) -> String {
        guard let user = self.user else {
            return ""
        }
        return user.id == u.id ? "我" : (u.sex == "女" ? "她" : "他")
    }
    
    static func getSelfText(id: Int) -> String {
        guard let user = self.user else {
            return ""
        }
        return user.id == id ? "我" : "他"
    }
    
    static func refreshUser() {
        if let u = user {
            MineService.loadUser(id: u.id).then{ result -> Void in
                user = result
                _ = user?.save()
            }
        }
    }
}
