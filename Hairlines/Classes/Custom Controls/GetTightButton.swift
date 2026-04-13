//
//  GetTightButton.swift
//  GetTighenUp
//
//  Created by Nemoo on 01/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class GetTightButton: UIButton {

 
    init() {
        super.init(frame: CGRect.zero)
        setup()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setup()
    }
    
    func setup() {
        self.layoutIfNeeded()
        
        titleLabel?.font = UIFont.appThemeMediumFontWithSize(14.0)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
//            self.applyGradient(withColours: [UIColor.buttonPrimary() , UIColor.buttonSecondry()], gradientOrientation: .horizontal)
            self.backgroundColor = UIColor.buttonPrimary()
            self.setTitleColor(UIColor.bgColor(), for: UIControl.State())
        }
        
        contentHorizontalAlignment = .center
        layer.borderWidth = 0.0
        layer.cornerRadius = 2.0
        isHidden = false
        alpha = 1.0
        isUserInteractionEnabled = true
    }
    
    func setEnabled() {
        setup()
    }
    
    func setDisabled() {
        self.layoutIfNeeded()
        backgroundColor = #colorLiteral(red: 0.8392156863, green: 0.8392156863, blue: 0.8392156863, alpha: 1)
        setTitleColor(#colorLiteral(red: 0.6235294118, green: 0.6196078431, blue: 0.6235294118, alpha: 1), for: UIControl.State())
        isUserInteractionEnabled = false
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.masksToBounds = true
        clipsToBounds = true
        layer.cornerRadius = 2.0
    }
}
