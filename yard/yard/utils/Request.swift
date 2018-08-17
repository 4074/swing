//
//  File.swift
//  huanono
//
//  Created by wen on 2016/12/24.
//  Copyright © 2016年 wenfeng. All rights reserved.
//

import Foundation
import Alamofire
import PromiseKit
import SwiftyJSON

class Request {
    static let host: String = {
        return ["https://yard.4074.name/api/", "https://yard.4074.name/api/", "http://169.254.107.123:4080/api/"][Config.env]
    }()
    
    static let appkey = "bnNslGIs4NyMHx3e"
    
    fileprivate static let stp: [String: ServerTrustPolicy] = [
        "10.0.0.2": .disableEvaluation,
        "yard.4074.name": .disableEvaluation
    ]
    
    static let requestManager: SessionManager = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        
        return SessionManager (
            configuration: config,
            serverTrustPolicyManager: ServerTrustPolicyManager(policies: stp)
        )
    }()
    
    static func get(_ url: String, params: [String: Any] = [:]) -> Promise<JSON> {
        return post(url, params: params, method: .get)
    }
    
    static func post(_ url: String, params: [String: Any] = [:], method: HTTPMethod = .post) -> Promise<JSON> {
        let url = host + url
        var params: [String: Any] = ["data": params]
        params["appkey"] = appkey
        
        if let user = AuthServive.user {
            params["userid"] = user.id
        }
        params["date"] = Utils.getTimestamp()
        
        print("Request: \(url)")
        print(params["data"] ?? [])
        return Promise{ fulfill, reject in
            requestManager.request(url, method: method, parameters: params, encoding: JSONEncoding.default).responseJSON { response in
                let result = response.result
                if result.isFailure || result.value == nil {
                    print("===============================================\n")
                    print("请求出错: \(url)")
                    print((String.init(data: response.data!, encoding: String.Encoding.utf8) ?? "")!)
                    print("\n===============================================")
                    
                    reject(result.error!)
                    
                    return
                }
                if let source = response.result.value {
                    let json = JSON(source)
                    if json["status"].boolValue {
                        fulfill(json["data"])
                    } else {
                        let error = NSError(domain: url, code: 601, userInfo: [
                            NSLocalizedDescriptionKey: json["message"].stringValue
                        ])
                        reject(error)
                        return
                    }
                }
            }
        }
    }
    
    static func upload(_ url: String, params: [String: Any] = [:], urls: [URL] = []) -> Promise<JSON> {
        let url = host + url
        
        return Promise{ fulfill, reject in
            Alamofire.upload(
                multipartFormData: { (multipartFormData) in
                    
                    for (key, value) in params {
                        if let string = value as? String {
                            multipartFormData.append(string.data(using: String.Encoding.utf8)!, withName: key)
                        }
                    }
                    
                    var index = 0
                    for url in urls {
                        multipartFormData.append(url, withName: "file-" + String(index))
                        index += 1
                    }
                },
                to: url,
                encodingCompletion: { encodingResult in
                    switch encodingResult {
                    case .success(let upload, _, _):
                        upload.responseJSON{ response in
                            let result = response.result
                            if result.isFailure || result.value == nil {
                                print("===============================================\n")
                                print("请求出错: \(url)")
                                print((String.init(data: response.data!, encoding: String.Encoding.utf8) ?? "")!)
                                print("\n===============================================")
                                
                                reject(result.error!)
                                
                                return
                            }
                            if let json = response.result.value {
                                fulfill(JSON(json))
                            }
                        }
                    case .failure(let encodingError):
                        print(encodingError)
                        reject(encodingError)
                    }
                }
            )
        }
    }
}
