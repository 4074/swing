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
import DeviceKit

struct RequestUploadFileItem {
    let fileName: String
    let type: String
    let data: Data
    
    static func fromImage(image: UIImage) -> RequestUploadFileItem {
        let size = image.asData()?.count ?? 0
        let s: CGFloat = size > 2024000 ? (size > 4048000 ? 0.6 : 0.7) : 0.8
        
        let data = image.jpegData(compressionQuality: s) ?? Data()

        return RequestUploadFileItem(
            fileName: UUID().uuidString,
            type: "image/jpeg",
            data: data
        )
    }
}

class Request {
    static let host: String = Config.host + "api/"
    
    static let appkey = "bnNslGIs4NyMHx3e"
    
    fileprivate static let stp: [String: ServerTrustPolicy] = [
        "10.249.45.164": .disableEvaluation,
        "yard.4074.name": .disableEvaluation
    ]
    
    static let requestManager: SessionManager = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 6
        
        return SessionManager (
            configuration: config,
            serverTrustPolicyManager: ServerTrustPolicyManager(policies: stp)
        )
    }()
    
    static func get(_ url: String, params: [String: Any] = [:]) -> Promise<JSON> {
        return post(url, params: params, method: .get)
    }
    
    static func createParams(source: [String: Any]) -> [String: Any] {
        var params: [String: Any] = ["data": source]
        params["appkey"] = appkey
        
        if let user = AuthServive.user {
            params["userid"] = user.id
        }
        params["date"] = Utils.getTimestamp()
        params["version"] = Config.version
        params["buildVersion"] = Config.buildVersion
        
        let device: [String: String] = [
            "id": UIDevice.current.identifierForVendor?.uuidString ?? "",
            "type": DeviceInfo.device.description,
            "name": DeviceInfo.device.name ?? "",
            "systemName": DeviceInfo.device.systemName ?? "",
            "systemVersion": DeviceInfo.device.systemVersion ?? "",
        ]
        params["device"] = device
        
        return params
    }
    
    static func post(_ url: String, params: [String: Any] = [:], method: HTTPMethod = .post) -> Promise<JSON> {
        let url = host + url
        let params = createParams(source: params)
        
        print("Request: \(url)")
        print(params["data"] ?? [])
        return Promise<JSON>{ seal in
            requestManager.request(url, method: method, parameters: params, encoding: JSONEncoding.default).responseJSON { response in
                let result = response.result
                if result.isFailure || result.value == nil {
                    print("===============================================\n")
                    print("请求出错: \(url)")
                    print((String.init(data: response.data!, encoding: String.Encoding.utf8) ?? "")!)
                    print("\n===============================================")
                    
                    seal.reject(result.error!)
                    
                    return
                }
                if let source = response.result.value {
                    let json = JSON(source)
                    if json["status"].boolValue {
                        seal.fulfill(json["data"])
                        
                        if json["evaluate"].boolValue {
                            MainService.evaluateApp()
                        }
                    } else {
                        let error = NSError(domain: url, code: 601, userInfo: [
                            NSLocalizedDescriptionKey: json["message"].stringValue
                        ])
                        seal.reject(error)
                        return
                    }
                }
            }
        }
    }
    
    static func upload(_ url: String, params: [String: Any] = [:], files: [RequestUploadFileItem] = []) -> Promise<JSON> {
        let url = host + url
        let params = createParams(source: params)
        
        return Promise<JSON>{ seal in
            Alamofire.upload(
                multipartFormData: { (multipartFormData) in
                    
                    for (key, value) in params {
                        if let string = value as? String {
                            
                            multipartFormData.append(string.data(using: String.Encoding.utf8)!, withName: key)
                        } else if let int = value as? Int {
                            multipartFormData.append(String(int).data(using: String.Encoding.utf8)!, withName: key)
                        } else if key == "data" {
                            do {
                                let d = try JSONSerialization.data(withJSONObject: value, options: JSONSerialization.WritingOptions())
                                multipartFormData.append(d, withName: key)
                            } catch {
                                print(error)
                            }
                            
                        }
                    }
                    
                    
                    var index = 0
                    for file in files {
                        multipartFormData.append(file.data, withName: "file-" + String(index), fileName: file.fileName, mimeType: file.type)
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
                                
                                seal.reject(result.error!)
                                
                                return
                            }
                            if let source = response.result.value {
                                let json = JSON(source)
                                if json["status"].boolValue {
                                    seal.fulfill(json["data"])
                                } else {
                                    let error = NSError(domain: url, code: 601, userInfo: [
                                        NSLocalizedDescriptionKey: json["message"].stringValue
                                        ])
                                    seal.reject(error)
                                    return
                                }
                            }
                        }
                    case .failure(let encodingError):
                        print(encodingError)
                        seal.reject(encodingError)
                    }
                }
            )
        }
    }
}
