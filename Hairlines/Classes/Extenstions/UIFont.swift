//
//  UIFont+VT.swift
//  Labour Choice
//
//  Created by Umair Afzal on 19/06/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import Foundation
import UIKit

extension UIFont {

    class func appThemeFontWithSize(_ fontSize: CGFloat) -> UIFont {
        
        if let font = UIFont(name: "uber_move_r", size: fontSize) {
            return font
        }
        
        return UIFont.systemFont(ofSize: fontSize)
    }
    
    class func appThemeBoldFontWithSize(_ fontSize: CGFloat) -> UIFont {
        
        if let font = UIFont(name: "uber_move_b", size: fontSize) {
            return font
        }
        
        return UIFont.systemFont(ofSize: fontSize)
    }
    
    class func appThemeMediumFontWithSize(_ fontSize: CGFloat) -> UIFont {
        
        if let font = UIFont(name: "uber_move_m", size: fontSize) {
            return font
        }
        
        return UIFont.systemFont(ofSize: fontSize)
    }
    
    class func appThemeLightFontWithSize(_ fontSize: CGFloat) -> UIFont {
        
        if let font = UIFont(name: "uber_move_l", size: fontSize) {
            return font
        }
        
        return UIFont.systemFont(ofSize: fontSize)
    }
    
    class func appThemeSemiBoldFontWithSize(_ fontSize: CGFloat) -> UIFont {
        
        if let font = UIFont(name: "ProximaNova-Semibold", size: fontSize) {
            return font
        }
        
        return UIFont.systemFont(ofSize: fontSize)
    }

    class func sevenSegmentFontWithSize(_ fontSize: CGFloat) -> UIFont {

        if let font = UIFont(name: "DBVTDTempBlack", size: fontSize) {
            return font
        }

        return UIFont.systemFont(ofSize: fontSize)
    }

    class func printAllFonts() {
        
        for fontFamilyName in UIFont.familyNames {
            
            for fontName in UIFont.fontNames(forFamilyName: fontFamilyName) {
                print("Family: \(fontFamilyName)     Font: \(fontName)")
            }
        }
    }
}
