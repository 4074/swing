//
//  WikiService.swift
//  yard
//
//  Created by wen on 2018/3/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit

class WikiService {
    static let urls = [
        "meta": "wiki/meta",
        "poetry": "wiki/poetry"
    ]
    
    static func loadMeta() -> Promise<WikiMeta> {
        return Request.get(urls["meta"]!).then{ response -> WikiMeta in
            var category = [WikiCategoryGroup]()
            var famous = [WikiPoemSummaryItem]()
            var author = [WikiAuthorGroup]()
            
            if response["status"].boolValue {
                for (_, item) in response["data"]["author"] {
                    if let letter = item["letter"].string {
                        var letter_author = [WikiAuthorGroupItem]()
                        for (_, a) in item["data"] {
                            letter_author.append(
                                WikiAuthorGroupItem(
                                    name: a["name"].stringValue,
                                    sentence: a["sentence"].stringValue,
                                    description: a["desc"].stringValue,
                                    dynasty: a["dynasty"].stringValue
                                )
                            )
                        }
                        
                        author.append(WikiAuthorGroup(letter: letter, authors: letter_author))
                    }
                }
                
                for (_, item) in response["data"]["famous"] {
                    famous.append(
                        WikiPoemSummaryItem(
                            title: item["title"].stringValue,
                            description: item["description"].stringValue,
                            author: item["author"].stringValue,
                            dynasty: item["dynasty"].stringValue
                        )
                    )
                }
                
                for (_, item) in response["data"]["category"] {
                    let type = item["type"].stringValue
                    var list = [WikiCategoryItem]()
                    
                    for (_, c) in item["data"] {
                        list.append(WikiCategoryItem(title: c["title"].stringValue, description: c["desc"].stringValue))
                    }
                    
                    category.append(WikiCategoryGroup(type: type, items: list))
                }
            }
            
            return WikiMeta(category: category, famous: famous, author: author)
        }
    }
    
    static func loadAuthorPoetry(_ author: WikiAuthorGroupItem) -> Promise<[WikiPoemSummaryItem]> {
        return Request.get(urls["poetry"]!, params: ["author": author.name]).then{ response -> [WikiPoemSummaryItem] in
            var result = [WikiPoemSummaryItem]()
            
            if response["status"].boolValue {
                for (_, item) in response["data"] {
                    result.append(
                        WikiPoemSummaryItem(
                            title: item["title"].stringValue,
                            description: item["description"].stringValue,
                            author: "", //item["author"].stringValue,
                            dynasty: item["dynasty"].stringValue
                        )
                    )
                }
            }
            
            return result
        }
    }
}






