//
//  User.swift
//  huanono
//
//  Created by wen on 2016/12/24.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import Foundation

class User: NSObject, NSCoding {
    var username: String
    var email: String
    var mobile: Int
    var role: Int
    var level: Int
    
    var token: String
    
    // MARK: Archiving Paths
    
    static let DocumentsDirectory = FileManager().urls(for: .documentDirectory, in: .userDomainMask).first!
    static let url = DocumentsDirectory.appendingPathComponent("user")
    //static let ArchiveURL = DocumentsDirectory
    
    func save() -> Bool {
        return NSKeyedArchiver.archiveRootObject(self, toFile: User.url.path)
    }
    
    static func loadUser() -> User? {
        return NSKeyedUnarchiver.unarchiveObject(withFile: User.url.path) as? User
    }
    
    init(username: String, email: String, mobile: Int, role: Int, level: Int, token: String) {
        self.username = username
        self.email = email
        self.mobile = mobile
        self.role = role
        self.level = level
        self.token = token
        
        super.init()
    }
    
    required convenience init(coder decoder: NSCoder) {
        let username = decoder.decodeObject(forKey: "username") as! String
        let email = decoder.decodeObject(forKey: "email") as! String
        let mobile = decoder.decodeInteger(forKey: "mobile")
        let role = decoder.decodeInteger(forKey: "role")
        let level = decoder.decodeInteger(forKey: "level")
        let token = (decoder.decodeObject(forKey: "token") as? String) ?? ""
        
        self.init(username: username, email: email, mobile: mobile, role: role, level: level, token: token)
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(username, forKey: "username")
        coder.encode(email, forKey: "email")
        coder.encode(mobile, forKey: "mobile")
        coder.encode(role, forKey: "role")
        coder.encode(level, forKey: "level")
        coder.encode(token, forKey: "token")
    }
}
