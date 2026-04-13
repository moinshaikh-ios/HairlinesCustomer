//
//  NSMutableAttributedString+VT.swift
//  Help Connect
//
//  Created by Umair Afzal on 18/01/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import Foundation
import UIKit

extension NSMutableAttributedString {

    @discardableResult func bold(_ text:String, color: UIColor = .black) -> NSMutableAttributedString {
        let attrs:[NSAttributedString.Key:AnyObject] = [NSAttributedString.Key(rawValue: NSAttributedString.Key.font.rawValue): UIFont.appThemeBoldFontWithSize(15.0), NSAttributedString.Key.foregroundColor: color]
        let boldString = NSMutableAttributedString(string: text, attributes:attrs)
        self.append(boldString)
        return self
    }
    
    @discardableResult func attributedString(withText text:String, color: UIColor = .black, alignment : NSTextAlignment, fontSize : CGFloat , fontTypeface : FontTypeface = FontTypeface.bold, isUnderLine: Bool = false, boldString : String? = nil) -> NSMutableAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        var attrs:[NSAttributedString.Key: Any] = [NSAttributedString.Key.foregroundColor: color, .paragraphStyle: paragraph]
        if isUnderLine
        {
            attrs[.underlineStyle] = NSUnderlineStyle.single.rawValue
        }
        switch fontTypeface {
        case .bold:
            attrs[NSAttributedString.Key.font] =  UIFont.appThemeBoldFontWithSize(fontSize)
        case .semiBold:
            attrs[NSAttributedString.Key.font] =  UIFont.appThemeSemiBoldFontWithSize(fontSize)
        case .medium:
            attrs[NSAttributedString.Key.font] =  UIFont.appThemeMediumFontWithSize(fontSize)
        case .seventSegment:
            attrs[NSAttributedString.Key.font] =  UIFont.sevenSegmentFontWithSize(fontSize)
        case .regular :
            attrs[NSAttributedString.Key.font] =  UIFont.appThemeFontWithSize(fontSize)
        default:
            attrs[NSAttributedString.Key.font] =  UIFont.systemFont(ofSize: fontSize)
        }
        let attributedString = NSMutableAttributedString(string: text, attributes:attrs)
        
        if let boldString = boldString
        {
            let range = (text as NSString).range(of: boldString)
            attributedString.addAttribute(NSAttributedString.Key.font, value: UIFont.appThemeBoldFontWithSize(fontSize), range: range)
        }
        
        self.append(attributedString)
        return self
    }
    
    func attributedString(withText text:String, color: UIColor = .black, alignment : NSTextAlignment, font : UIFont, underlineString: String? = nil, boldString : String? = nil, blodFont : UIFont? = nil) -> NSMutableAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        let attrs:[NSAttributedString.Key: Any] = [NSAttributedString.Key.foregroundColor: color, .paragraphStyle: paragraph, .font : font]
        
        let attributedString = NSMutableAttributedString(string: text, attributes:attrs)
        
        if let boldString = boldString
        {
            let range = (text as NSString).range(of: boldString)
            attributedString.addAttribute(NSAttributedString.Key.font, value: blodFont ?? UIFont.systemFont(ofSize: font.pointSize + 4.0), range: range)
        }
        
        if let underlineString = underlineString
        {
            let range = (text as NSString).range(of: underlineString)
            attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range)
        }
        
        self.append(attributedString)
        return self
    }

    @discardableResult func normal(_ text:String)->NSMutableAttributedString {
        let normal = NSAttributedString(string: text, attributes: [NSAttributedString.Key.foregroundColor : UIColor.black])
        self.append(normal)
        return self
    }
    
    func attributedString(withText text:String, color: UIColor = .black, textColor: UIColor = .black ,colorChnageString: [String]?, linkable : Bool = false, links : [String]?, font : UIFont) -> NSMutableAttributedString {
        
        let attrs:[NSAttributedString.Key: Any] = [NSAttributedString.Key.foregroundColor: textColor, .font : font]
        let attributedString = NSMutableAttributedString(string: text, attributes:attrs)
        
        if let colorChnageString = colorChnageString {
            
            for (index, colorChangeText) in colorChnageString.enumerated() {
                let range = (text as NSString).range(of: colorChangeText)
                
                if linkable {
                    attributedString.addAttribute(NSAttributedString.Key.link, value: links?[index] ?? "http://www.google.com", range: range)
                }
                attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: color, range: range)
            }
        }
        self.append(attributedString)
        return self
    }
}
