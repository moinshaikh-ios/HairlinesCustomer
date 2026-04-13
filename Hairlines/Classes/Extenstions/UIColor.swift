//
//  UIColor+VT.swift
//  passManager
//
//  Created by Umair on 6/19/17.
//  Copyright © 2017 Umair. All rights reserved.
//

import Foundation
import UIKit

extension UIColor {

    class func CustomColorFromHexaWithAlpha (_ hex:String, alpha:CGFloat) -> UIColor {
        var cString:String = hex.trimmingCharacters(in:(CharacterSet.whitespacesAndNewlines as CharacterSet) as CharacterSet).uppercased()

        if cString.hasPrefix("#") {
            cString = cString.substring(from: cString.index(cString.startIndex, offsetBy: 1))
        }

        if cString.count != 6 {
            return UIColor.gray
        }

        var rgbValue:UInt32 = 0
        Scanner(string: cString).scanHexInt32(&rgbValue)

        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(alpha)
        )
    }

    func convertImage() -> UIImage {
        let rect : CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)
        UIGraphicsBeginImageContext(rect.size)
        let context : CGContext = UIGraphicsGetCurrentContext()!
        context.setFillColor(self.cgColor)
        context.fill(rect)
        let image: UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()

        return image
    }

    class func appThemeBlackColor(_ alpha: CGFloat = 1.0) -> UIColor {
        let hex = "2d3939"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: alpha)
    }

    class func createAccountButtonBackGroundColorWithAlpha(_ alpha: CGFloat) -> UIColor {
        let hex = "00A9BB"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: alpha)
    }

    class func emailTextFieldBorderColor() -> UIColor {
        let hex = "bdbdbd"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }

    class func PasswordTextFieldBorderColor() -> UIColor {
        let hex = "e0e0df"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }

    class func appThemeButtonColor() -> UIColor {
        let hex = "ee5e29"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }

    class func appThemeColor() -> UIColor {
        let hex = "FFFFFF"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }
    
    //MARK:- TextField's Color
    
    class func emailTextFiledPlaceHolderTextColor() -> UIColor {
        let hex = "b8b8b8"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }
    
    class func textFieldTextColor() -> UIColor {
        return UIColor.init(named: "TextFieldColor") ?? UIColor.clear
    }
    
    class func placeholderInActive() -> UIColor {
        return UIColor.init(named: "PlaceholderInactive") ?? UIColor.clear
    }
    
    class func placeholderActive() -> UIColor {
        return UIColor.init(named: "PlaceholderActive") ?? UIColor.clear
    }
    
    class func textFieldPlaceHolderColor() -> UIColor {
        let hex = "404553"
        return UIColor.CustomColorFromHexaWithAlpha(hex, alpha: 1.0)
    }
    
    class func errorViewColor() -> UIColor {
        return #colorLiteral(red: 0.8352941176, green: 0.1607843137, blue: 0.1529411765, alpha: 1)
    }
    
    
    //MARK:- Buttons Color
    
    class func buttonPrimary() -> UIColor {
        return UIColor.init(named: "ButtonPrimaryColor") ?? UIColor.clear
    }
    
    class func buttonSecondry() -> UIColor {
        return UIColor.init(named: "ButtonPrimaryRight") ?? UIColor.clear
    }
    
    class func ButtonTextColor() -> UIColor {
        return UIColor.init(named: "ButtonTextColor") ?? UIColor.clear
    }
    
    class func splashButton() -> UIColor {
      return .gray
    }
    
    class func sliderGradientColor() -> UIColor {
        return UIColor.init(named: "SliderGradient") ?? UIColor.clear
    }
    
    //MARK:- Controls Color
    
    class func RadioCheckInActive() -> UIColor {
        return UIColor.init(named: "RadioActive") ?? UIColor.clear
    }
    
    class func RadioCheckActive() -> UIColor {
        return UIColor.init(named: "RadioInactive") ?? UIColor.clear
    }
    
    //MARK:- Text Color
    
    class func titlesHeading() -> UIColor {
        return UIColor.init(named: "TitleColor") ?? UIColor.clear
    }
    
    class func cardSectionSubTitle() -> UIColor {
        return UIColor.init(named: "SectionColor") ?? UIColor.clear
    }
    
    class func descriptionTextDark() -> UIColor {
        return UIColor.init(named: "DescriptionTextDark") ?? UIColor.clear
    }
    
    class func descriptionTextLight() -> UIColor {
        return UIColor.init(named: "DescriptionTextLight") ?? UIColor.clear
    }
    
    class func navigationTitle() -> UIColor {
        return UIColor.init(named: "NavigationTitle") ?? UIColor.clear
    }
    
    //MARK:- Layers Color
    
    class func bgColor() -> UIColor {
        return UIColor.init(named: "BGColor") ?? UIColor.clear
    }
    
    class func cardColor() -> UIColor {
        return UIColor.init(named: "CardColor") ?? UIColor.clear
    }
    
    class func cardStock() -> UIColor {
        return UIColor.init(named: "CardColor") ?? UIColor.clear
    }
    
    class func popUpBg() -> UIColor {
        return UIColor.init(named: "PopupBG") ?? UIColor.clear
    }
}
