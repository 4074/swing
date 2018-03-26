//
//  Wiki.swift
//  yard
//
//  Created by wen on 2018/3/8.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import Foundation

struct WikiMeta {
    let category: [WikiCategoryGroup]
    let famous: [WikiPoemSummaryItem]
    let author: [WikiAuthorGroup]
}

struct WikiCategoryItem {
    let title: String
    let description: String
}

struct WikiCategoryGroup {
    let type: String
    let items: [WikiCategoryItem]
}

struct WikiPoemSummaryItem {
    let id: String
    let title: String
    let description: String
    let author: String
    let dynasty: String
}

struct WikiPoetryContent {
    let id: String
    let title: String
    let author: String
    let paragraghs: [String]
}

struct WikiPoetry {
    let content: WikiPoetryContent
}

struct WikiAuthorGroup {
    let letter: String
    let authors: [WikiAuthorGroupItem]
}

struct WikiAuthorGroupItem {
    let name: String
    let sentence: String
    let description: String
    let dynasty: String
}
