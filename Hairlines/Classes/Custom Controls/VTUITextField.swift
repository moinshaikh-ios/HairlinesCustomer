//
//  VTUITextField.swift
//  TradesMen
//
//  Created by Umer on 15/01/2019.
//  Copyright © 2019 Umer. All rights reserved.
//

import Foundation
import UIKit
import SkyFloatingLabelTextField

@objc protocol VTUITextFieldDelegate {
    @objc optional func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool
    func textFieldDidEndEditing(_ textField: UITextField)
    func textFieldDidBeginEditing(_ textField: UITextField)
}

class VTUITextField: SkyFloatingLabelTextField, UITextFieldDelegate {
    
    var isCreditCardTextField = false
    var isExpirayDateTextField =  false
    var isCvvField = false
    var isMobileNumberField = false
    var isVerificationCodeTextField = false
    var textFieldDelegate : VTUITextFieldDelegate?
    var isShowTitleLabel = true
    var customPlaceholder = ""
    var isLocationTextField = false
    var isAgeTextField = false
    var relationTextField = false
    var isPassword = false
    var isConfirmPassword = false
    
    var isResidanceName = false
    var isInstitute = false
    var isEmailValid = false
    var isFirstName = false
    var isLastName = false
    
    @IBInspectable open var titleText: String = "" {
        didSet {
            self.title = titleText.localized
        }
    }
    
    required init(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)!
        setupPlaceHolder()
        setupPadding()
        self.delegate = self
    }
    
    required override init(frame: CGRect) {
        super.init(frame: frame)
        setupPlaceHolder()
        setupPadding()
        self.delegate = self
    }
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        _ = super.textRect(forBounds: bounds)
        var rect = CGRect(
            x: self.textAlignment == .center ? 0 : 10, // 10
            y: isVerificationCodeTextField ? 0 : 10,
            width: bounds.size.width - 15,
            height: bounds.size.height
        )
        
        if isLocationTextField {
            rect = CGRect(
                x: self.textAlignment == .center ? 0 : 10, // 10
                y: 0,
                width: bounds.size.width - 28,  //- 25,
                height: bounds.size.height
            )
        }
        return rect
    }
    
    override func titleLabelRectForBounds(_ bounds: CGRect, editing: Bool) -> CGRect {
        
        if editing {
            return CGRect(x: self.textAlignment == .center ? 0 : 11, y: isVerificationCodeTextField ? 0 : 10, width: bounds.size.width - 10, height: titleHeight())
        }
        
        return CGRect(x: 0, y: titleHeight(), width: bounds.size.width-10, height: titleHeight())
    }
    
    override open func editingRect(forBounds bounds: CGRect) -> CGRect {
        var rect = CGRect(
            x: self.textAlignment == .center ? 0 : 10, // 10
            y: isVerificationCodeTextField ? 0 : 10,
            width: bounds.size.width - 15,
            height: bounds.size.height
        )
        
        if isLocationTextField {
            rect = CGRect(
                x: self.textAlignment == .center ? 0 : 10, // 10
                y: 0,
                width: bounds.size.width - 28,  //- 25,
                height: bounds.size.height
            )
        }
        
        return rect
    }
    
    
    override open func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        let rect = CGRect(
            x: self.textAlignment == .center ? 0 : 10, //10
            y: isVerificationCodeTextField ? 0 : 10,
            width: bounds.size.width,
            height: bounds.size.height
        )
        return rect
    }
    
    
    override func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        var textRect = super.rightViewRect(forBounds: bounds)
        textRect.origin.x -= 00 // 10
        return textRect
    }
    
    func setupPlaceHolder() {
        
        self.titleColor = UIColor.init(named: "PlaceholderInactive")!
        self.selectedTitleColor = UIColor.init(named: "PlaceholderInactive")!
        
        self.attributedPlaceholder = NSAttributedString(string: self.placeholder ?? "", attributes: [NSAttributedString.Key.foregroundColor: UIColor.init(named: "PlaceholderInactive") ?? .white, NSAttributedString.Key.font: UIFont.appThemeFontWithSize(16.0)])
        
        
        self.lineView.isHidden = true
        //self.title = self.placeholder ?? ""
        self.lineColor = UIColor(named: "PlaceholderActive") ?? .clear
        self.selectedLineColor = UIColor(named: "PlaceholderActive") ?? .clear
        self.backgroundColor = .clear
        
        self.titleFormatter = { (text: String) -> String in // to avoid Upper casing of title
            return text
        }
        
        self.font = UIFont.appThemeFontWithSize(14.0)
        self.titleLabel.font = UIFont.appThemeFontWithSize(16.0)
        self.titleLabel.isUserInteractionEnabled = false
        self.titleLabel.textColor = UIColor.init(named: "PlaceholderInactive") ?? .white
        self.titleFont = UIFont.appThemeFontWithSize(14.0)
        self.setTitleVisible(true)
//        self.updateTitleLabel(false)
        self.placeholderColor = UIColor.init(named: "PlaceholderInactive") ?? .white
        //self.autocapitalizationType = .sentences
        self.borderStyle = .none
        
        //make textField round
        //        let maskPath = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: [.topLeft, .topRight, .bottomRight, .bottomLeft], cornerRadii: CGSize(width: 5.0, height: 0.0))
        //        let maskLayer = CAShapeLayer()
        //        maskLayer.path = maskPath.cgPath
        //        self.layer.mask = maskLayer
        //        self.layer.masksToBounds = false
        //        self.clipsToBounds = false
        
        
        self.layoutIfNeeded()
//        self.borderStyle = .roundedRect
//        self.layer.shadowRadius = 2.0
//        self.layer.masksToBounds = true
        
        // Adding Border
        self.layer.masksToBounds = false
        self.layer.cornerRadius = 2.0
        self.layer.backgroundColor = UIColor.white.cgColor
        self.layer.borderColor = UIColor.cardColor().cgColor
        self.layer.borderWidth = 1.0
        
        // Adding Shadow
        self.layer.shadowColor = UIColor.clear.cgColor
        self.layer.shadowOffset = CGSize.zero
        self.layer.shadowOpacity = 0.2
        self.layer.shadowRadius = 3.0
        
        self.bringSubviewToFront(self.titleLabel)
        if isVerificationCodeTextField {
            self.font = UIFont.appThemeMediumFontWithSize(30.0)
            self.textAlignment = .center
        }
    }

    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"

        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    func setupPadding() {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 10.0, height: self.frame.size.height))
        rightView = paddingView
        leftView = paddingView
        leftViewMode = .always
        rightViewMode = .always
    }
    
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        
        if action == #selector(UIResponderStandardEditActions.paste(_:)) {
            return false
        }
        return super.canPerformAction(action, withSender: sender)
    }
    
    
    // MARK: - UITextField Delegate
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        return self.textFieldDelegate?.textFieldShouldBeginEditing?(textField) ?? true
//        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.resignFirstResponder()
        return false
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        self.errorMessage = ""
        
        //        self.selectedTitleColor = UIColor.init(named: "placeholder Active")!
        //        self.titleColor = UIColor.init(named: "placeholder Inactive")!
        //        self.selectedLineColor = UIColor.init(named: "Field Active") ?? .clear
        //        self.lineColor = UIColor.init(named: "Field Inactive") ?? .clear
        if isCreditCardTextField {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 20 {
                textField.resignFirstResponder()
                return false
            }
            
            textField.text = currentText.grouping(every: 4, with: " ")
            return false
            
        } else if isExpirayDateTextField {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 6 {
                textField.resignFirstResponder()
                return false
            }
            
            textField.text = currentText.grouping(every: 2, with: "/")
            return false
            
        } else if isCvvField {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 4 {
                textField.resignFirstResponder()
                return false
            }
        } else if isVerificationCodeTextField {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 2 {
                textField.resignFirstResponder()
                return false
            }
        } else if isAgeTextField {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 3 {
                textField.resignFirstResponder()
                return false
            }
        } else if relationTextField {
            let allowedCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
            let allowedCharacterSet = CharacterSet(charactersIn: allowedCharacters)
            let typedCharacterSet = CharacterSet(charactersIn: string)
            let alphabet = allowedCharacterSet.isSuperset(of: typedCharacterSet)
            return alphabet
        } else if isPassword || isConfirmPassword {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 9 {
                textField.resignFirstResponder()
                return false
            }
        } else if isResidanceName || isInstitute {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            let currentLength: Int = currentText.count
            
            if currentLength == 51 {
                textField.resignFirstResponder()
                return false
            }
        } else if isFirstName || isLastName {
            let maxLength = 30
            let currentString = (textField.text ?? "") as NSString
            let newString = currentString.replacingCharacters(in: range, with: string) as NSString
            
            let allowedCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
            let allowedCharacterSet = CharacterSet(charactersIn: allowedCharacters)
            let typedCharacterSet = CharacterSet(charactersIn: string)
            let alphabet = allowedCharacterSet.isSuperset(of: typedCharacterSet)
            
            if newString.length <= maxLength && alphabet {
                return true
            }
            //textField.resignFirstResponder()
            return false
        } else if isEmailValid {
            guard let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) else { return true }
            if !isValidEmail(currentText){
                self.errorMessage = "Invalid Email Format"
                
            } else {
                self.errorMessage = ""
            }
            
        }
        
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textFieldDelegate?.textFieldDidBeginEditing(textField)
        self.titleColor = UIColor.init(named: "PlaceholderInactive")!
        self.selectedTitleColor = UIColor.init(named: "PlaceholderInactive")!
        self.textColor = UIColor.init(named: "PlaceholderActive")!
        self.selectedLineColor = UIColor.init(named: "PlaceholderActive") ?? .clear
        self.lineColor = UIColor.init(named: "PlaceholderActive") ?? .clear
        
        if isMobileNumberField && textField.text == "" {
            textField.text = "+1"
        }
        
        if isVerificationCodeTextField {
            textField.font = UIFont.appThemeBoldFontWithSize(18.0)
            textField.textAlignment = .center
            self.placeholder = ""
        } else if !isShowTitleLabel {
            self.placeholder = ""
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textFieldDelegate?.textFieldDidEndEditing(textField)
        self.titleColor = UIColor.init(named: "PlaceholderInactive")!
        self.selectedTitleColor = UIColor.init(named: "PlaceholderActive")!
        if isVerificationCodeTextField {
            if textField.text?.utf16.count != 1 {
                self.placeholder = ""
            }
        } else if !isShowTitleLabel {
            
            if textField.text?.utf16.count == 0 {
                self.placeholder = customPlaceholder
            }
        }
    }
}
