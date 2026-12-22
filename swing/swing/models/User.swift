//
//  User.swift
//  huanono
//
//  Created by wen on 2016/12/24.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import Foundation
import SwiftyJSON

class User: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    var id: Int
    var username: String
    var signature: String
    var avatar: String
    var cover: String
    var email: String
    var mobile: Int
    var role: Int
    var level: Int
    
    var sex: String
    var birthday: String
    var location: String
    
    var token: String
    
    // MARK: Archiving Paths
    
    static var DocumentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    static let url = DocumentsDirectory.appendingPathComponent("user")
    //static let ArchiveURL = DocumentsDirectory
    
    func save() -> Bool {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true)
            try data.write(to: User.url, options: .atomic)
            return true
        } catch {
            return false
        }
    }
    
    func toLite() -> UserLite {
        return UserLite(
            id: id,
            type: "user",
            username: username,
            avatar: avatar
        )
    }
    
    func clone() -> User {
        return User(id: id, username: username, signature: signature, avatar: avatar, cover: cover, email: email, mobile: mobile, role: role, level: level, sex: sex, birthday: birthday, location: location, token: token)
    }
    
    static func parse(json: JSON) -> User {
        return User(
            id: json["id"].intValue,
            username: json["username"].stringValue,
            signature: json["signature"].stringValue,
            avatar: json["avatar"].stringValue,
            cover: json["cover"].stringValue,
            email: json["email"].stringValue,
            mobile: json["mobile"].intValue,
            role: json["role"].intValue,
            level: json["level"].intValue,
            sex: json["sex"].stringValue,
            birthday: json["birthday"].stringValue,
            location: json["location"].stringValue,
            token: json["token"].stringValue
        )
    }
    
    static func remove() {
        try? FileManager.default.removeItem(at: url)
    }
    
    static func load() -> User? {
        guard let data = try? Data(contentsOf: User.url) else {
            return nil
        }
        do {
            let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
            unarchiver.requiresSecureCoding = false
            unarchiver.setClass(User.self, forClassName: "yard.User")
            unarchiver.setClass(User.self, forClassName: "huanono.User")
            unarchiver.setClass(User.self, forClassName: "swing.User")
            defer { unarchiver.finishDecoding() }
            return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? User
        } catch {
            return nil
        }
    }
    
    init(id: Int, username: String, signature: String, avatar: String, cover: String, email: String, mobile: Int, role: Int, level: Int, sex: String, birthday: String, location: String, token: String) {
        self.id = id
        self.username = username
        self.signature = signature
        self.avatar = avatar
        self.cover = cover
        self.email = email
        self.mobile = mobile
        self.role = role
        self.level = level
        self.sex = sex
        self.birthday = birthday
        self.location = location
        self.token = token
        
        super.init()
    }
    
    required convenience init?(coder decoder: NSCoder) {
        let id = decoder.decodeInteger(forKey: "id")
        let username = (decoder.decodeObject(of: NSString.self, forKey: "username") as String?) ?? ""
        let signature = (decoder.decodeObject(of: NSString.self, forKey: "signature") as String?) ?? ""
        let avatar = (decoder.decodeObject(of: NSString.self, forKey: "avatar") as String?) ?? ""
        let cover = (decoder.decodeObject(of: NSString.self, forKey: "cover") as String?) ?? ""
        let email = (decoder.decodeObject(of: NSString.self, forKey: "email") as String?) ?? ""
        let mobile = decoder.decodeInteger(forKey: "mobile")
        let role = decoder.decodeInteger(forKey: "role")
        let level = decoder.decodeInteger(forKey: "level")
        let sex = (decoder.decodeObject(of: NSString.self, forKey: "sex") as String?) ?? ""
        let birthday = (decoder.decodeObject(of: NSString.self, forKey: "birthday") as String?) ?? ""
        let location = (decoder.decodeObject(of: NSString.self, forKey: "location") as String?) ?? ""
        let token = (decoder.decodeObject(of: NSString.self, forKey: "token") as String?) ?? ""
        
        self.init(id: id, username: username, signature: signature, avatar: avatar, cover: cover, email: email, mobile: mobile, role: role, level: level, sex: sex, birthday: birthday, location: location, token: token)
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: "id")
        coder.encode(username, forKey: "username")
        coder.encode(signature, forKey: "signature")
        coder.encode(avatar, forKey: "avatar")
        coder.encode(cover, forKey: "cover")
        coder.encode(email, forKey: "email")
        coder.encode(mobile, forKey: "mobile")
        coder.encode(role, forKey: "role")
        coder.encode(level, forKey: "level")
        coder.encode(sex, forKey: "sex")
        coder.encode(birthday, forKey: "birthday")
        coder.encode(location, forKey: "location")
        coder.encode(token, forKey: "token")
    }
    
    func getTags() -> [String] {
        var tags = [String]()
        tags.append(sex.isEmpty ? "性别" : sex)
        tags.append(birthday.isEmpty ? "出生年代" : Utils.getDecade(birthday: birthday))
        tags.append(location.isEmpty ? "居住地" : location)
        return tags
    }
}
