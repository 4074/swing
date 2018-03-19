//
//  Routers.swift
//  huanono
//
//  Created by wen on 2017/7/14.
//  Copyright © 2017年 wenfeng. All rights reserved.
//

import Foundation
import Alamofire

enum PostRouter: URLRequestConvertible {
    
    case list()
    case create([String: Any])
    
    func asURLRequest() throws -> URLRequest {
        
        let url: URL = {
            var path: String!
            switch self {
            case .list:
                path = "post/list"
            case .create:
                path = "post/create"
            }
            
            return URL(string: Request.host + path)!
        }()
        
        var method: HTTPMethod {
            switch self {
            case .list:
                return .get
            case .create:
                return .post
            }
        }
            
        let params: ([String: Any]?) = {
            switch self {
            case .list:
                return nil
            case .create(let post):
                return post
            }
        }()
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method.rawValue
        
        let encoding = JSONEncoding.default
        return try encoding.encode(urlRequest, with: params)
    }
}



