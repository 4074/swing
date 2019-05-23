//
//  WikiService.swift
//  yard
//
//  Created by wen on 2018/3/15.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import PromiseKit
import SwiftyJSON

class WikiService {
    static let urls = [
        "meta": "wiki/meta",
        "group": "wiki/group",
        "poetry": "wiki/poetry",
        "poetry_detail": "wiki/poetry_detail",
        "poetry_content": "wiki/poetry_content",
        "poetry_by_collection": "wiki/poetry_by_collection",
        "search": "wiki/search",
        "readEnd": "wiki/read-end",
        
        "like": "poetry/like",
        "comment": "poetry/comment",
        "modify": "poetry/createPoetryModify",
        "modifyList": "poetry/modifyList"
    ]
    
    static func loadMeta() -> Promise<WikiMeta> {
        return Request.post(urls["meta"]!).map{ response -> WikiMeta in
            var group: [(key: String, title: String)] = []
            for (_, item) in response["group"] {
                group.append((item["key"].stringValue, item["title"].stringValue))
            }
            
            return WikiMeta(group: group)
        }
    }
    
    static func loadAuthorGroup() -> Promise<[WikiAuthorGroup]> {
        return Request.post(urls["group"]!, params: ["type": "author"]).map{ response -> [WikiAuthorGroup] in
            var author = [WikiAuthorGroup]()
            for (_, item) in response["group"] {
                if let letter = item["letter"].string {
                    var letter_author = [WikiAuthorGroupItem]()
                    for (_, a) in item["data"] {
                        letter_author.append(
                            WikiAuthorGroupItem(
                                name: a["name"].stringValue,
                                sentence: a["poetry"].stringValue,
                                description: a["desc"].stringValue,
                                dynasty: a["dynasty"].stringValue,
                                count: a["count"].intValue
                            )
                        )
                    }
                    author.append(WikiAuthorGroup(letter: letter, authors: letter_author))
                }
            }
            
            return author
        }
    }
    
    static func loadGroup(type: String) -> Promise<[WikiCollectionGroup]> {
        return Request.post(urls["group"]!, params: ["type": type]).map{ response -> [WikiCollectionGroup] in
            var collection = [WikiCollectionGroup]()
            
            for (_, item) in response["group"] {
                let type = item["type"].stringValue
                var list = [WikiCollectionItem]()
                
                for (_, c) in item["data"] {
                    list.append(
                        WikiCollectionItem(
                            id: c["_id"].stringValue,
                            title: c["title"].stringValue,
                            icon: "",
                            description: c["desc"].stringValue,
                            poetrys: []
                        )
                    )
                }
                
                collection.append(WikiCollectionGroup(type: type, items: list))
            }

            return collection
        }
    }
    
    static func loadCollectionPoetry(collection: WikiCollectionItem) -> Promise<[WikiCollectionPoetryGroup]> {
        return Request.post(urls["poetry_by_collection"]!, params: ["id": collection.id]).map{ response -> [WikiCollectionPoetryGroup] in
            var result = [WikiCollectionPoetryGroup]()
            
            for (_, group) in response {
                let title = group["title"].stringValue
                var data = [WikiPoetrySummaryItem]()
                
                for (_, item) in group["data"] {
                    data.append(
                        WikiPoetrySummaryItem(
                            id: item["_id"].stringValue,
                            title: item["title"].stringValue,
                            description: item["description"].stringValue,
                            author: item["author"].stringValue,
                            dynasty: item["dynasty"].stringValue
                        )
                    )
                }
                
                result.append(
                    WikiCollectionPoetryGroup(title: title, data: data)
                )
            }
            
            return result
        }
    }
    
    static func loadAuthorPoetry(_ author: WikiAuthorGroupItem) -> Promise<(list: [WikiPoetrySummaryItem], author: WikiAuthorGroupItem)> {
        return Request.post(urls["poetry"]!, params: ["author": author.name]).map{ response -> (list: [WikiPoetrySummaryItem], author: WikiAuthorGroupItem) in
            var list = [WikiPoetrySummaryItem]()
            
            for (_, item) in response["list"] {
                list.append(
                    WikiPoetrySummaryItem(
                        id: item["_id"].stringValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        author: "", //item["author"].stringValue,
                        dynasty: item["dynasty"].stringValue
                    )
                )
            }
            
            let author = WikiAuthorGroupItem.parse(json: response["author"])
            
            return (list, author)
        }
    }
    
    static func loadPoetryDetail(_ poetry: WikiPoetrySummaryItem) -> Promise<WikiPoetry> {
        return Request.post(urls["poetry_detail"]!, params: ["id": poetry.id]).map{ response -> WikiPoetry in
            let content = response["content"]
            var paragraghs = [String]()
            
            for (_, p) in response["content"]["paragraphs"] {
                paragraghs.append(p.stringValue)
            }
            
            let poetryContent = WikiPoetryContent.parse(json: content)

            let action = response["action"]
            let poetryAction = WikiPoetryAction(
                uid: action["uid"].intValue,
                pid: content["_id"].stringValue,
                like: action["like"].boolValue
            )
            
            let info = response["info"]
            var poetryInfo = WikiPoetryInfo(
                likes: [],
                comments: []
            )
            for (_, item) in info["comments"] {
                poetryInfo.comments.append(
                    Comment.parse(json: item)
                )
            }
            for (_, item) in info["likes"] {
                poetryInfo.likes.append(
                    UserLite.parse(json: item)
                )
            }
            
            let result = WikiPoetry(
                author: WikiAuthorGroupItem.parse(json: response["author"]),
                content: poetryContent,
                action: poetryAction,
                info: poetryInfo,
                readHistoryId: response["readHistoryId"].int
            )
            return result
        }
    }
    
    static func readEnd(uid: Int, hid: Int, duration: Int) -> Void {
        let url = urls["readEnd"]!
        _ = Request.post(url, params: ["uid": uid, "hid": hid, "duration": duration])
    }
    
    static func loadPoetryContent(_ poetry: WikiPoetrySummaryItem) -> Promise<WikiPoetryContent> {
        return Request.post(urls["poetry_content"]!, params: ["id": poetry.id]).map{ response -> WikiPoetryContent in
            let content = response["content"]
            return WikiPoetryContent.parse(json: content)
        }
    }
    
    static func loadPoetryContent(id: String) -> Promise<WikiPoetryContent> {
        return loadPoetryContent(
            WikiPoetrySummaryItem(
                id: id,
                title: "",
                description: "",
                author: "",
                dynasty: ""
            )
        )
    }
    
    static func search(keyword: String) -> Promise<(authors: [WikiAuthorGroupItem], poetrys: [WikiPoetrySummaryItem])> {
        return Request.post(urls["search"]!, params: ["keyword": keyword]).map{ response -> (authors: [WikiAuthorGroupItem], poetrys: [WikiPoetrySummaryItem]) in
            var authors = [WikiAuthorGroupItem]()
            var poetrys = [WikiPoetrySummaryItem]()
            
            for (_, item) in response["authors"] {
                authors.append(
                    WikiAuthorGroupItem(
                        name: item["name"].stringValue,
                        sentence: item["poetry"].stringValue,
                        description: item["desc"].stringValue,
                        dynasty: item["dynasty"].stringValue,
                        count: item["count"].intValue
                    )
                )
            }
            
            for (_, item) in response["poetrys"] {
                poetrys.append(
                    WikiPoetrySummaryItem(
                        id: item["_id"].stringValue,
                        title: item["title"].stringValue,
                        description: item["description"].stringValue,
                        author: item["author"].stringValue,
                        dynasty: item["dynasty"].stringValue
                    )
                )
            }
            
            return (authors, poetrys)
        }
        
    }
    
    static func likePoetry(uid: Int, pid: String, like: Bool) -> Promise<Bool> {
        return Request.post(urls["like"]!, params: ["uid": uid, "pid": pid, "like": like, "time": Utils.getTimestamp()]).map{ response -> Bool in
            print(response)
            return true
        }
    }
    
    static func commentPoetry(uid: Int, pid: String, content: String) -> Promise<Comment> {
        let time = Utils.getTimestamp()
        return Request.post(urls["comment"]!, params: ["uid": uid, "pid": pid, "content": content, "time": time]).map{ response -> Comment in
            let comment = response["comment"]
            return Comment.parse(json: comment)
        }
    }
    
    static func loadModify(params: [String: Any]) -> Promise<[PoetryModify]> {
        return Request.post(urls["modifyList"]!, params: params).map{ response -> [PoetryModify] in
            var list = [PoetryModify]()
            for (_, item) in response["list"] {
                list.append(PoetryModify.parse(json: item))
            }
            return list
        }
        
    }
    
    static func createModify(uid: Int, pid: String, content: String) -> Promise<Void> {
        let date = Utils.getTimestamp()
        return Request.post(urls["modify"]!, params: ["uid": uid, "pid": pid, "content": content, "date": date]).map{ response -> Void in }
    }
    
    static func getIconColorForCollection(collection: WikiCollectionItem) -> ((light: UIColor, dark: UIColor)?) {
//        let weiboColors: [UIColor] = [Theme.color.weibo.blue, Theme.color.weibo.green, Theme.color.weibo.orange, Theme.color.weibo.red]
//        return (UIColor.clear, weiboColors[Int.random(in: 0..<weiboColors.count)])
        let colors: [String: (light: UIColor, dark: UIColor)] = [
            "小学": Theme.color.yixinList.green,
            "初中": Theme.color.yixinList.red,
            "高中": Theme.color.yixinList.orange,
            
            "唐诗三百": Theme.color.yixinList.cyan,
            "宋词三百": Theme.color.yixinList.red,
            "古诗十九": Theme.color.yixinList.green,
            "诗经": Theme.color.yixinList.yellow,
            "楚辞": Theme.color.yixinList.blue,
            "乐府": Theme.color.yixinList.red,
            
            "婉约": Theme.color.yixinList.cyan,
            "豪放": Theme.color.yixinList.red,
            "田园": Theme.color.yixinList.green,
            "边塞": Theme.color.yixinList.yellow,
            "哲理": Theme.color.yixinList.blue,
            
            "爱国": Theme.color.yixinList.red,
            "离别": Theme.color.yixinList.orange,
            "思乡": Theme.color.yixinList.blueGray,
            "送别": Theme.color.yixinList.blue,
            "爱情": Theme.color.yixinList.red,
            
            "思念": Theme.color.yixinList.bluePurple,
            "闺怨": Theme.color.yixinList.red,
            "友情": Theme.color.yixinList.cyanLight,
            "悼亡": Theme.color.yixinList.purple,
            
            "春天": Theme.color.yixinList.green,
            "夏天": Theme.color.yixinList.red,
            "秋天": Theme.color.yixinList.orange,
            "冬天": Theme.color.yixinList.bluePurple,
            
            "春节": Theme.color.yixinList.red,
            "元宵": Theme.color.yixinList.bluePurple,
            "寒食": Theme.color.yixinList.cyanLight,
            "清明": Theme.color.yixinList.green,
            "端午": Theme.color.yixinList.blueGray,
            
            "七夕": Theme.color.yixinList.bluePurple,
            "中秋": Theme.color.yixinList.cyan,
            "重阳": Theme.color.yixinList.yellow,
            
            "雨": Theme.color.yixinList.cyanLight,
            "雪": Theme.color.yixinList.purple,
            "风": Theme.color.yixinList.green,
            "花": Theme.color.yixinList.red,
            "鸟": Theme.color.yixinList.greenBlue,
            
            "梅花": Theme.color.yixinList.blueGray,
            "荷花": Theme.color.yixinList.red,
            "菊花": Theme.color.yixinList.orange,
            "柳树": Theme.color.yixinList.blue,
            "月亮": Theme.color.yixinList.purple,
            
            "山": Theme.color.yixinList.bluePurple,
            "水": Theme.color.yixinList.cyanLight,
            "马": Theme.color.yixinList.red,
            "长江": Theme.color.yixinList.cyan,
            "黄河": Theme.color.yixinList.yellow,
        ]
        
        return colors[collection.title]
    }
}






