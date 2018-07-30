//
//  DiscoverPickupMatchViewController.swift
//  yard
//
//  Created by wen on 2018/4/12.
//  Copyright © 2018年 wenfeng. All rights reserved.
//

import UIKit

class DiscoverPickupMatchViewController: UIViewController {

    var matchIndex: Int = 0
    var backgroundImageView: UIImageView!
    var navigationBar: UINavigationBar!
    
    var poetryLabel: UILabel!
    var countLabel: UILabel!
    var answerView: DiscoverPickupAnswerCollectionView!
    var collectionView: DiscoverPickupWordCollectionView!
    
    var spinView: (component: UIView, spin: UIActivityIndicatorView)!
    
    var dataSource: PickupMatch!
    var questionIndex: Int = 0
    var answer = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initView()
        
        loadData()
    }
    
    func initView() {
        Shaper.setPickupBackground(view: view)
        
        navigationBar = Shaper.addDefaultNavigationBar(view: view, title: "第\(matchIndex)关")
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.isTranslucent = true
        navigationBar.backgroundColor = .clear
        navigationBar.titleTextAttributes = [NSAttributedStringKey.foregroundColor: Theme.color.pickup.black]
        
        let backButton = Shaper.addBackButton(navigationBar, action: #selector(self.goBack))
        backButton.tintColor = Theme.color.pickup.cyan
        
        poetryLabel = UILabel()
        view.addSubview(poetryLabel)
        poetryLabel.snp.makeConstraints { (make) in
            make.leading.equalToSuperview().inset(16)
            make.top.equalTo(navigationBar.snp.bottom).offset(32)
        }
        poetryLabel.setFont(Theme.font.text.withSize(16))
        poetryLabel.setTextColor(Theme.color.pickup.black)
        poetryLabel.text = " "
        
        countLabel = UILabel()
        view.addSubview(countLabel)
        countLabel.snp.makeConstraints { (make) in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalTo(poetryLabel)
        }
        countLabel.setFont(Theme.font.text.withSize(16))
        countLabel.setTextColor(Theme.color.pickup.black)
        countLabel.text = "1 / 4"
        
        answerView = DiscoverPickupAnswerCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 80))
        view.addSubview(answerView)
        answerView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.width.equalTo(answerView.frame.width)
            make.top.equalTo(poetryLabel.snp.bottom).offset(44)
            make.height.equalTo(answerView.itemSize.height)
        }
        
        collectionView = DiscoverPickupWordCollectionView(frame: CGRect(x: 0, y: 0, width: view.frame.width - 32, height: 300))
        view.addSubview(collectionView)
        print(collectionView.frame)
        collectionView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.top.equalTo(answerView.snp.bottom).offset(44)
            make.width.equalTo(collectionView.frame.width)
            make.height.equalTo(collectionView.frame.height)
        }
        collectionView.didChange = answerDidChange
        
        spinView = Shaper.createSpinView(view: view)
        view.addSubview(spinView.component)
        spinView.spin.color = Theme.color.pickup.cyan
        spinView.component.backgroundColor = .clear
        spinView.component.snp.makeConstraints { (make) in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
        }
    }
    
    func loadData() {
        view.toggleSpinView(spinView, visible: true)
        DiscoverService.loadPickupMatch(index: matchIndex).then{ result -> Void in
            self.dataSource = result
            self.questionIndex = 0
            self.resetAnswer()
            self.renderView()
            }.always {
                self.view.toggleSpinView(self.spinView, visible: false)
        }
    }
    
    func renderView() {
        let question = dataSource.questions[questionIndex]
        poetryLabel.text = question.poetry.title
        countLabel.text = String(questionIndex + 1) + " / " + String(dataSource.questions.count)
        answerView.data = answer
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
        
        answerView.data = answer
        
        if selected.count == answer.count {
            let got = checkAnswer()
            if !got {
                answerView.textColor = Theme.color.pickup.red
            } else {
                
                for s in selected {
                    dataSource.words[s].active = false
                }
                collectionView.data = dataSource.words
                
                if questionIndex < dataSource.questions.count - 1 {
                    nextQuestion()
                    collectionView.selectEnabled = true
                } else {
                    nextMatch()
                }
            }
        } else {
            answerView.textColor = Theme.color.pickup.black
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
    
    func nextMatch() {
        matchIndex += 1
        navigationBar.topItem?.title = "第\(matchIndex)关"
        loadData()
    }
    
    @objc
    func goBack() {
        navigationController?.popViewController(animated: true)
    }
}
