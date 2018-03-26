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
        "poetry": "wiki/poetry",
        "poetry_detail": "wiki/poetry_detail"
    ]
    
    static func loadMeta() -> Promise<WikiMeta> {
        return Request.post(urls["meta"]!).then{ response -> WikiMeta in
            var category = [WikiCategoryGroup]()
            var famous = [WikiPoemSummaryItem]()
            var author = [WikiAuthorGroup]()
            

            for (_, item) in response["author"] {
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
            
            for (_, item) in response["famous"] {
                famous.append(
                    WikiPoemSummaryItem(
                        id: item["_id"].stringValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        author: item["author"].stringValue,
                        dynasty: item["dynasty"].stringValue
                    )
                )
            }
            
            for (_, item) in response["category"] {
                let type = item["type"].stringValue
                var list = [WikiCategoryItem]()
                
                for (_, c) in item["data"] {
                    list.append(WikiCategoryItem(title: c["title"].stringValue, description: c["desc"].stringValue))
                }
                
                category.append(WikiCategoryGroup(type: type, items: list))
            }
            
            
            return WikiMeta(category: category, famous: famous, author: author)
        }
    }
    
    static func loadAuthorPoetry(_ author: WikiAuthorGroupItem) -> Promise<[WikiPoemSummaryItem]> {
        return Request.post(urls["poetry"]!, params: ["author": author.name]).then{ response -> [WikiPoemSummaryItem] in
            var result = [WikiPoemSummaryItem]()
            
            for (_, item) in response {
                result.append(
                    WikiPoemSummaryItem(
                        id: item["_id"].stringValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        author: "", //item["author"].stringValue,
                        dynasty: item["dynasty"].stringValue
                    )
                )
            }
            
            return result
        }
    }
    
    static func loadPoetryDetail(_ poetry: WikiPoemSummaryItem) -> Promise<WikiPoetry> {
        return Request.post(urls["poetry_detail"]!, params: ["id": poetry.id]).then{ response -> WikiPoetry in
            var paragraghs = [String]()
            for (_, p) in response["content"]["paragraphs"] {
                paragraghs.append(p.stringValue)
            }
            
            let content = WikiPoetryContent(
                id: response["content"]["_id"].stringValue,
                title: response["content"]["title"].stringValue,
                author: response["content"]["author"].stringValue,
                paragraghs: paragraghs
            )

            let result = WikiPoetry(content: content)
            return result
        }
    }
}






