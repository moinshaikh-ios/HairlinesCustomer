//
//  MLSliderRuler.swift
//  MLSilderRulerView
//
//  Created by Zeshan on 2018/1/25.
//  Copyright © 2018 . All rights reserved.
//

import UIKit

let DISTANCELEFTANDRIGHT: CGFloat = 8.0
let DISTANCEVALUE: CGFloat = 8
let DISTANCETOPANDBOTTOM: CGFloat = 5.0

class MLSliderRulerScrollView: UIScrollView {
    
    var rulerValue: CGFloat = 0.0
    
    var maxValue: CGFloat = 24.0
    var minValue: CGFloat = 0.0
    
    var rulerCount: Int {
        return Int(maxValue - minValue)
    }
    
    var rulerAverage: CGFloat = 15
    
    var isShowShortSymbol = true
    var isSmallModel: Bool = true
    
    var binary: Int = 4
    
    var ruleFont = UIFont.systemFont(ofSize: 12)
    
    var longSymbolColor = UIColor.gray {
        didSet {
            longSymbol.strokeColor = longSymbolColor.cgColor
        }
    }
    var middleSymbolColor = UIColor.gray {
        didSet {
            middleSymbol.strokeColor = middleSymbolColor.cgColor
        }
    }
    var shortSymbolColor = UIColor.gray {
        didSet {
            shortSymbol.strokeColor = shortSymbolColor.cgColor
        }
    }
    
    fileprivate lazy var longSymbol: CAShapeLayer = {
        let shapeLayer = CAShapeLayer()
        shapeLayer.strokeColor = longSymbolColor.cgColor
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineWidth = 0.5
        shapeLayer.lineCap = CAShapeLayerLineCap.butt
        return shapeLayer
    }()
    
    fileprivate lazy var middleSymbol: CAShapeLayer = {
        let shapeLayer = CAShapeLayer()
        shapeLayer.strokeColor = middleSymbolColor.cgColor
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineWidth = 0.5
        shapeLayer.lineCap = CAShapeLayerLineCap.butt
        return shapeLayer
    }()
    
    fileprivate lazy var shortSymbol: CAShapeLayer = {
        let shapeLayer = CAShapeLayer()
        shapeLayer.strokeColor = shortSymbolColor.cgColor
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineWidth = 0.5
        shapeLayer.lineCap = CAShapeLayerLineCap.butt
        return shapeLayer
    }()
    
    

    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupsubviews()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupsubviews() {
        layer.addSublayer(shortSymbol)
        layer.addSublayer(middleSymbol)
        layer.addSublayer(longSymbol)
        backgroundColor = UIColor(red: 250/255.0, green: 250/255.0, blue: 250/255.0, alpha: 1)
        
        
    }
    
    
    func drawRuler() {
        
        layer.sublayers?.forEach({ (sublayer) in
            
            if sublayer.isKind(of: CATextLayer.self) {
                sublayer.removeFromSuperlayer()
            }
        })
        
        let longPathRef = CGMutablePath()
        //let middlePathRef = CGMutablePath()
        let shortPathRef = CGMutablePath()
        
        for idx in 0 ... rulerCount {
            
            let i = CGFloat(idx)
            
            let rule = CATextLayer()
            rule.foregroundColor = UIColor.lightGray.cgColor
            rule.font = ruleFont
            rule.fontSize = ruleFont.pointSize
            rule.contentsScale = UIScreen.main.scale
            rule.string = "" //String(format: "%.0f", (i + minValue) * rulerAverage)
            
            let textSize = (rule.string as! NSString).size(withAttributes: [NSAttributedString.Key.font : ruleFont])
            rule.bounds = CGRect(origin: CGPoint.zero, size: textSize)
            
            if idx % Int(binary) == 0 {
                
                longPathRef.move(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i , y: DISTANCETOPANDBOTTOM + textSize.height + 15))
                longPathRef.addLine(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i, y: 0))
                rule.position = CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i, y: 5 + textSize.height / 2)
                layer.addSublayer(rule)
                
            } else if idx % Int(binary / 2) == 0 {
                
                longPathRef.move(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i , y: DISTANCETOPANDBOTTOM + textSize.height + 5))
                longPathRef.addLine(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i, y: 0))
                
                
            } else if isShowShortSymbol == true {
                
                shortPathRef.move(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i , y: DISTANCETOPANDBOTTOM + textSize.height + 5))
                shortPathRef.addLine(to: CGPoint(x: DISTANCELEFTANDRIGHT + DISTANCEVALUE * i, y: 0))
                
            }
        }
        
        shortSymbol.path = shortPathRef
        middleSymbol.path = longPathRef
        longSymbol.path = longPathRef
        

    
        
        if (isSmallModel) {
            
            contentInset = UIEdgeInsets(top: 0, left: bounds.width / 2 - DISTANCELEFTANDRIGHT, bottom: 0, right: bounds.width / 2 - DISTANCELEFTANDRIGHT)
            contentOffset = CGPoint(x: DISTANCEVALUE * ((rulerValue - minValue) / rulerAverage) - bounds.width + (bounds.width / 2 + DISTANCELEFTANDRIGHT), y: 0)
            
        } else {
            contentOffset = CGPoint(x: DISTANCEVALUE * ((rulerValue - minValue) / rulerAverage) - bounds.width / 2.0 + DISTANCELEFTANDRIGHT, y: 0)
        }
        
        contentSize = CGSize(width: CGFloat(rulerCount) * DISTANCEVALUE + DISTANCELEFTANDRIGHT * 2, height: bounds.height)
        
    }
    
    /*
     // Only override draw() if you perform custom drawing.
     // An empty implementation adversely affects performance during animation.
     override func draw(_ rect: CGRect) {
     // Drawing code
     }
     */
    
}
