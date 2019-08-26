//
//  PickupMatchView.swift
//  yard
//
//  Created by wen on 2018/10/23.
//  Copyright © 2018 wenfeng. All rights reserved.
//

import UIKit
import VisualEffectView

class PickupMatchView: UIView {

    var poetryViews = [PickupMatchPoetryView]()
    var collectionView: DiscoverPickupWordCollectionView!
    var dataSource: PickupMatch!
    var questionIndex: Int = 0
    var answer = [String]()
    var disableIndex: [Int] = []
    
    var done: ((PickupMatch) -> Void)?
    var fail: (() -> Void)?
    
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
            poetryView.backgroundColor = Theme.color.black.withAlphaComponent(0.1)
            poetryView.snp.makeConstraints { (make) in
                make.leading.equalToSuperview()
                make.trailing.equalToSuperview()
                if let last = poetryViews.last {
                    make.top.equalTo(last.snp.bottom).offset(16)
                } else {
                    make.top.equalToSuperview()
                }
                make.height.equalTo(poetryView.frame.height)
            }
            poetryViews.append(poetryView)
        }
        
        collectionView = DiscoverPickupWordCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width, height: 300))
        collectionView.backgroundColor = Theme.color.black.withAlphaComponent(0.1)
        addSubview(collectionView)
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
        poetryViews[index].answerView.disableIndex = disableIndex
        poetryViews[index].answerView.data = answer
    }
    
    func renderView() {
        renderPoetryView(index: questionIndex)
        
        collectionView.selected.removeAll()
        collectionView.data = dataSource.words
    }
    
    func resetAnswer() {
        var answers = [String]()
        for s in dataSource.questions[questionIndex].answer {
            answers.append(String(s))
        }
        answer = Array(repeating: "", count: dataSource.questions[questionIndex].answer.count)
//        answer[0] = answers[0]
//        answer[1] = answers[1]
        disableIndex = [0, 1]
        
        for i in disableIndex {
            let s = answers[i]
            answer[i] = s
            for wi in 0..<dataSource.words.count {
                if dataSource.words[wi].text == s, dataSource.words[wi].active {
                    dataSource.words[wi].active = false
                    break
                }
            }
        }
    }
    
    func answerDidChange(_ selected: [Int]) {
        collectionView.selectEnabled = selected.count + disableIndex.count < answer.count
        
        var index = 0
        for i in 0..<answer.count {
            if !disableIndex.contains(i) {
                answer[i] = index < selected.count ? dataSource.words[selected[index]].text : ""
                index += 1
            }
        }
        
        poetryViews[questionIndex].answerView.data = answer
        
        if selected.count + disableIndex.count == answer.count {
            let got = checkAnswer()
            if !got {
                poetryViews[questionIndex].answerView.textColor = Theme.textColor.darkRed
                fail?()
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
            poetryViews[questionIndex].answerView.textColor = DiscoverPickupListViewController.textColor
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
    var disableIndex: [Int] = []
    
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
            make.leading.equalToSuperview().inset(12)
            make.top.equalToSuperview().inset(8)
            make.height.equalTo(20)
        }
        titleLabel.setFont(Theme.font.text.withSize(14))
        titleLabel.setTextColor(Theme.color.pickup.black)
        
        countLabel = UILabel()
        addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(12)
            make.centerY.equalTo(titleLabel)
        }
        countLabel.setFont(Theme.font.text.withSize(14))
        countLabel.setTextColor(Theme.color.pickup.black)
        
        checkLabel = UILabel()
        addSubview(checkLabel)
        checkLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(12)
            make.centerY.equalTo(titleLabel)
        }
        checkLabel.setFont(UIFont.ionicon(of: 24))
        checkLabel.text = String.ionicon(with: .iosCheckmarkCircleOutline)
        checkLabel.textColor = DiscoverPickupListViewController.textColor
        checkLabel.isHidden = true
        
        answerView = DiscoverPickupAnswerCollectionView(frame: CGRect(x: 0, y: 0, width: frame.width - 64, height: 32))
        addSubview(answerView)
        answerView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.width.equalTo(answerView.frame.width)
            make.top.equalTo(titleLabel.snp.bottom).offset(24)
            make.height.equalTo(answerView.itemSize.height)
        }
        
        frame = CGRect(x: 0, y: 0, width: frame.width, height: 20 + answerView.itemSize.height + 24 + 24)
    }
}

class PickupMatchDoneView: UIView {
    
    var backgroundView: UIView!
    var contentView: UIView!
    var titleLabel: UILabel!
    var timeLabel: UILabel!
    var descriptionLabel: UILabel!
    var poetryButton: UIButton!
    var nextButton: UIButton!
    var closeButton: UIButton!
    
    var didNext: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func toggle(visible: Bool, second: Int? = nil) {
        if let s = second {
            
            var time = ""
            var description = ""
            if s < 60 {
                description = "全村的希望！"
                time = String(s) + "秒"
            } else {
                if s < 120 {
                    description = "算有点水平吧"
                } else {
                    description = "有点慢哦～"
                }
                
                let m = s / 60
                time = String(m) + "分"
                if s % 60 != 0 {
                    time += String(s % 60) + "秒"
                }
            }
            
            timeLabel.text = "过关啦！用时" + time + ","
            descriptionLabel.text = description
            
        }
        isHidden = !visible
    }
    
    func initView() {
        isHidden = true
        
        backgroundView = UIView()
        addSubview(backgroundView)
        backgroundView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        backgroundView.backgroundColor = Theme.color.black.withAlphaComponent(0.2)
//        let tap = UITapGestureRecognizer(target: self, action: #selector(handleBackground))
//        backgroundView.addGestureRecognizer(tap)
        
        contentView = UIView(frame: CGRect(x: 48, y: 180, width: frame.width - 96, height: 220))
        addSubview(contentView)
        contentView.backgroundColor = Theme.color.black.withAlphaComponent(0.4)
        
        contentView.layer.shadowColor = Theme.color.black.cgColor
        contentView.layer.shadowRadius = 8
        contentView.layer.shadowOpacity = 0.2
        contentView.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        let visualEffectView = VisualEffectView(frame: bounds)
//        visualEffectView.colorTint = Theme.color.black
//        visualEffectView.colorTintAlpha = 0.1
        visualEffectView.blurRadius = 8
        contentView.addSubview(visualEffectView)
        visualEffectView.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        
//        titleLabel = UILabel()
//        contentView.addSubview(titleLabel)
//        titleLabel.snp.makeConstraints { (make) in
//            make.centerX.equalToSuperview()
//            make.top.equalToSuperview()
//            make.height.equalTo(52)
//        }
//        titleLabel.font = Theme.font.text.withSize(18)
//        titleLabel.textColor = Theme.textColor.w1.withAlphaComponent(0.6)
//        titleLabel.text = "过 关 啦！"
        
        timeLabel = UILabel()
        contentView.addSubview(timeLabel)
        timeLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(24)
            make.top.equalToSuperview().inset(24)
        }
        timeLabel.font = Theme.font.text.withSize(14)
        timeLabel.textColor = Theme.textColor.w1.withAlphaComponent(0.6)
        timeLabel.text = "过关啦！用时2分56秒，"
        
        descriptionLabel = UILabel()
        contentView.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(timeLabel.snp.bottom).offset(44)
        }
        descriptionLabel.font = Theme.font.text.withSize(20)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = Theme.textColor.w1.withAlphaComponent(0.9)
        descriptionLabel.text = "算有点水平吧"
        
        nextButton = UIButton()
        contentView.addSubview(nextButton)
        nextButton.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(52)
        }
        nextButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.9), for: .normal)
        nextButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.6), for: .highlighted)
        nextButton.titleLabel?.font = Theme.font.text.withSize(16)
        nextButton.setTitle("下一关", for: .normal)
        nextButton.addTarget(self, action: #selector(handleNext), for: .touchUpInside)
        
        closeButton = UIButton()
        contentView.addSubview(closeButton)
        closeButton.snp.makeConstraints { (make) in
            make.top.equalToSuperview()
            make.trailing.equalToSuperview()
            make.width.equalTo(60)
            make.height.equalTo(48)
        }
        closeButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.6), for: .normal)
        closeButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.4), for: .highlighted)
        closeButton.titleLabel?.font = UIFont.ionicon(of: 32)
        closeButton.setTitle(String.ionicon(with: .iosClose), for: .normal)
        closeButton.addTarget(self, action: #selector(handleBackground), for: .touchUpInside)
        
        
        let titleLine = UIView()
        contentView.addSubview(titleLine)
        titleLine.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalTo(nextButton)
            make.height.equalTo( UIScreen.main.scale == 3 ? 0.4 : 0.5)
        }
        titleLine.backgroundColor = Theme.color.black.withAlphaComponent(0.6)
        
//        poetryButton = UIButton()
//        contentView.addSubview(poetryButton)
//        poetryButton.snp.makeConstraints { (make) in
//            make.trailing.equalToSuperview().inset(24)
//            make.bottom.equalTo(nextButton.snp.top).offset(-8)
//            make.height.equalTo(24)
//        }
//        poetryButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.6), for: .normal)
//        poetryButton.setTitleColor(Theme.textColor.w1.withAlphaComponent(0.4), for: .highlighted)
//        poetryButton.titleLabel?.font = Theme.font.text.withSize(12)
//        poetryButton.setTitle("查看诗词 >", for: .normal)
//        poetryButton.addTarget(self, action: #selector(handleNext), for: .touchUpInside)

    }
    
    @objc
    func handleBackground() {
        toggle(visible: false)
    }
    
    @objc
    func handleNext() {
        toggle(visible: false)
        didNext?()
    }
}
