//
//  Store.swift
//  yard
//
//  Created by wen on 2018/4/20.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation
import CoreData

class Store {
    
    static let shared = Store()
    
    var entityName = "StoreEntity"
    var container: NSPersistentContainer!
    
    init() {
        container = NSPersistentContainer(name: "Model")
        container.loadPersistentStores { (d, err) in
            if let e = err {
                print("loadPersistentStores fail")
                print(e)
            }
        }
    }
    
    func setup() {
        wiki.search.initKeyword()
    }
    
    func getItemData(_ key: String, block: ((StoreEntity?) -> Void)?) {
        Store.shared.container.viewContext.perform {
            let request = NSFetchRequest<StoreEntity>(entityName: self.entityName)
            request.predicate = NSPredicate(format: "key=%@", key)
            var data: StoreEntity?
            
            do {
                let result = try request.execute()
                print(result)
                if let first = result.first {
                    data = first
                }
            } catch {
                print(error)
            }
            
            if let b = block {
                b(data)
            }
        }
    }
    
    func saveItemData(_ key: String, data: Data) {

        getItemData(key) { (entity) in
            if let e = entity {
                e.setValue(data, forKey: "data")
            } else {
                let item = NSEntityDescription.insertNewObject(forEntityName: self.entityName, into: self.container.viewContext)
                item.setValue(key, forKey: "key")
                item.setValue(data, forKey: "data")
            }
            do {
                try self.container.viewContext.save()
            } catch {
                print(error)
            }
        }

    }
}


extension Store {
    struct wiki {
        struct search {
            static let keywordStoreKey = "WikiSearchKeyword"
            static var keywords = [String]()
            static let keywordMaxCount = 100
            
            static func insertKeyword(_ keyword: String) -> Void {
                self.removeKeyword(keyword)
                keywords.insert(keyword, at: 0)
                
                if keywords.count > keywordMaxCount {
                    keywords = Array(keywords[0..<keywordMaxCount])
                }
                
                saveKeyword()
            }
            
            static private func saveKeyword() {
                do {
                    let data = try JSONEncoder().encode(keywords)
                    Store.shared.saveItemData(keywordStoreKey, data: data)
                } catch {
                    print(error)
                }
            }
            
            static func initKeyword() {
                Store.shared.getItemData(keywordStoreKey, block: { source -> Void in
                    if let s = source, let d = s.data {
                        do {
                            keywords = try JSONDecoder().decode([String].self, from: d)
                        } catch {
                            print(error)
                        }
                    }
                })
            }
            
            static func getKeyword(_ count: Int = 8) -> [String] {
                return Array(keywords[0..<min(keywords.count, count)])
            }
            
            static func removeKeyword(_ keyword: String) {
                if let index = keywords.firstIndex(of: keyword) {
                    keywords.remove(at: index)
                    saveKeyword()
                }
            }
        }
    }
}



