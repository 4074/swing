//
//  PickupMatchView.swift
//  yard
//
//  Created by wen on 2018/10/23.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit

class PickupMatchView: UIView {

    var poetryViews = [PickupMatchPoetryView]()
    var collectionView: DiscoverPickupWordCollectionView!
    var dataSource: PickupMatch!
    var questionIndex: Int = 0
    var answer = [String]()
    
    var done: ((PickupMatch) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render() {
        resetAnswer()
        renderMatch()
        
        if dataSource.got {
            for index in 0..<dataSource.questions.count {
                renderPoetryView(index: index)
                var ansArr = [String]()
                for a in dataSource.questions[index].answer {
                    let s = String(a)
                    ansArr.append(s)
                    if let i = dataSource.words.firstIndex(where: { (w) -> Bool in
                        return w.text == s && w.active
                    }) {
                        dataSource.words[i].active = false
                    }
                }
                poetryViews[index].answerView.data = ansArr
                poetryViews[index].got = true
            }
            collectionView.data = dataSource.words
            collectionView.selectEnabled = false
        }
    }
    
    func renderMatch() {
        for _ in 0..<dataSource.questions.count {
            let poetryView = PickupMatchPoetryView(frame: CGRect(x: 0, y: 0, width: frame.width, height: 80))
            addSubview(poetryView)
            poetryView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                if let last = poetryViews.last {
                    make.top.equalTo(last.snp.bottom).offset(32)
                } else {
                    make.top.equalToSuperview()
                }
                make.height.equalTo(poetryView.frame.height)
            }
            poetryViews.append(poetryView)
        }
        
        collectionView = DiscoverPickupWordCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width, height: 300))
        addSubview(collectionView)
        print(collectionView.frame)
        collectionView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(poetryViews.last!.snp.bottom).offset(32)
            make.width.equalTo(collectionView.frame.width)
            make.height.equalTo(collectionView.frame.height)
        }
        
        collectionView.didChange = answerDidChange
        
        renderView()
    }
    
    func renderPoetryView(index: Int) {
        let question = dataSource.questions[index]
        poetryViews[index].titleLabel.text = question.poetry.title
        poetryViews[index].countLabel.text = String(index + 1) + " / " + String(dataSource.questions.count)
        poetryViews[index].answerView.data = answer
    }
    
    func renderView() {
        renderPoetryView(index: questionIndex)
        
        collectionView.selected.removeAll()
        collectionView.data = dataSource.words
    }
    
    func resetAnswer() {
        answer = Array(repeating: "", count: dataSource.questions[questionIndex].answer.count)
    }
    
    func answerDidChange(_ selected: [Int]) {
        collectionView.selectEnabled = selected.count < answer.count
        
        for i in 0..<answer.count {
            answer[i] = i < selected.count ? dataSource.words[selected[i]].text : ""
        }
        
        poetryViews[questionIndex].answerView.data = answer
        
        if selected.count == answer.count {
            let got = checkAnswer()
            if !got {
                poetryViews[questionIndex].answerView.textColor = Theme.textColor.red
            } else {
                for s in selected {
                    dataSource.words[s].active = false
                }
                collectionView.data = dataSource.words
                
                if questionIndex < dataSource.questions.count - 1 {
                    poetryViews[questionIndex].got = true
                    nextQuestion()
                    collectionView.selectEnabled = true
                } else {
                    poetryViews[questionIndex].got = true
                    if let d = done {
                        d(dataSource)
                    }
                }
            }
        } else {
            poetryViews[questionIndex].answerView.textColor = Theme.textColor.black
        }
    }
    
    func checkAnswer() -> Bool {
        let got = dataSource.questions[questionIndex].answer == answer.joined(separator: "")
        return got
    }
    
    func nextQuestion() {
        questionIndex += 1
        resetAnswer()
        renderView()
    }

}

class PickupMatchPoetryView: UIView {
    
    var titleLabel: UILabel!
    var countLabel: UILabel!
    var answerView: DiscoverPickupAnswerCollectionView!
    var checkLabel: UILabel!
    var got: Bool = false {
        didSet {
            countLabel.isHidden = got
            checkLabel.isHidden = !got
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func initView() {
        titleLabel = UILabel()
        addSubview(titleLabel)
        titleLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(20)
        }
        titleLabel.setFont(Theme.font.text.withSize(14))
        titleLabel.setTextColor(Theme.color.pickup.black)
        
        countLabel = UILabel()
        addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(titleLabel)
        }
        countLabel.setFont(Theme.font.text.withSize(14))
        countLabel.setTextColor(Theme.color.pickup.black)
        
        checkLabel = UILabel()
        addSubview(checkLabel)
        checkLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(titleLabel)
        }
        checkLabel.setFont(UIFont.ionicon(of: 24))
        checkLabel.text = String.ionicon(with: .mdCheckmarkCircleOutline)
        checkLabel.textColor = Theme.textColor.green
        checkLabel.isHidden = true
        
        answerView = DiscoverPickupAnswerCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width - 64, height: 32))
        addSubview(answerView)
        answerView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.width.equalTo(answerView.frame.width)
            make.top.equalTo(titleLabel.snp.bottom).offset(24)
            make.height.equalTo(answerView.itemSize.height)
        }
        
        frame = CGRect(x: 0, y: 0, width: frame.width, height: 20 + answerView.itemSize.height + 24)
    }
}
