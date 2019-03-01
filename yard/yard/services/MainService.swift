//
//  MainService.swift
//  huanono
//
//  Created by wen on 2017/1/2.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import UIKit
import SwiftyJSON
import StoreKit

class MainService {
    static var defaultSetting: Setting = Setting(withoutImageOnWifi: true)
    static var setting: Setting  = {
        return defaultSetting
    }()
    
    static func loadSetting() {
        if let s = Setting.loadFromStore() {
            self.setting = s
        }
    }
    
    static func getRootViewController() -> UINavigationController {
        let result = UINavigationController(rootViewController: TabViewController())
//        result.navigationBar.isHidden = true
        result.isNavigationBarHidden = true

        return result
    }
    
    static func pushUserViewController(navigation: UINavigationController?, user: UserLite) {
        let controller = UserViewController()
        controller.user = user
        navigation?.pushViewController(controller, animated: true)
    }
    
    static func gotoAppStore() {
        let url = "itms-apps://itunes.apple.com/app/id1424887123"
        UIApplication.shared.open(URL(string: url)!, options: [:], completionHandler: nil)
    }
    
    static func evaluateApp() {
        if #available(iOS 10.3, *) {
            SKStoreReviewController.requestReview()
        }
    }
}
