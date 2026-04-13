//
//  String+VT.swift
//  Labour Choice
//
//  Created by Umair Afzal on 19/06/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import UIKit
import Foundation

extension String {
    
    func removeSpace() ->String
    {
        return self.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlFragmentAllowed) ?? ""
    }
    
    static var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    var date: Date? {
        return String.dateFormatter.date(from: self)
    }
    
    var length: Int {
        return self.count
    }
    
    func fromBase64() -> String
    {
        let data = Data(base64Encoded: self, options: NSData.Base64DecodingOptions(rawValue: 0))
        return String(data: data!, encoding: String.Encoding.utf8)!
    }
    
    func toBase64() -> String
    {
        let data = self.data(using: String.Encoding.utf8)
        return data!.base64EncodedString(options: NSData.Base64EncodingOptions(rawValue: 0))
    }
    
    func isValidEmail() -> Bool {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        
        let result =  emailPredicate.evaluate(with: self)
        
        return result
        
    }
    
    func isValidPassword() -> Bool {
        
        if length >= 8 {
            return true
            
        } else {
            return false
        }
    }
    
    static func makeTextUnderLineAndCenter(preText: String, underLineText: String, postText: String) -> NSAttributedString {
        
        let style = NSMutableParagraphStyle()
        style.alignment = NSTextAlignment.center
        
        let underlineAttrs = [NSAttributedString.Key.font: UIFont.appThemeFontWithSize(16.0) as AnyObject, NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue as AnyObject, NSAttributedString.Key.paragraphStyle: style as AnyObject]
        let attributedString = NSMutableAttributedString(string:underLineText, attributes:underlineAttrs as [NSAttributedString.Key:AnyObject])
        
        let lightAttr = [NSAttributedString.Key.font: UIFont.appThemeFontWithSize(16.0) as AnyObject, NSAttributedString.Key.paragraphStyle: style as AnyObject]
        let finalAttributedText = NSMutableAttributedString(string:preText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        let postText = NSMutableAttributedString(string:postText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        finalAttributedText.append(attributedString)
        finalAttributedText.append(postText)
        
        return finalAttributedText
    }
    
    static func makeTextBold(_ preBoldText:String, boldText:String, postBoldText:String, fontSzie:CGFloat) -> NSAttributedString {
        
        let boldAttrs = [NSAttributedString.Key.font: UIFont.appThemeBoldFontWithSize(fontSzie) as AnyObject]
        let attributedString = NSMutableAttributedString(string:boldText, attributes:boldAttrs as [NSAttributedString.Key:AnyObject])
        
        let lightAttr = [NSAttributedString.Key.font: UIFont.appThemeFontWithSize(fontSzie) as AnyObject]
        let finalAttributedText = NSMutableAttributedString(string:preBoldText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        let postText = NSMutableAttributedString(string:postBoldText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        finalAttributedText.append(attributedString)
        finalAttributedText.append(postText)
        
        return finalAttributedText
    }
    
    static func makeTextSemiBold(_ preBoldText:String, boldText:String, postBoldText:String, fontSzie:CGFloat) -> NSAttributedString {
        
        let boldAttrs = [NSAttributedString.Key.font : UIFont.appThemeSemiBoldFontWithSize(fontSzie) as AnyObject]
        let attributedString = NSMutableAttributedString(string:boldText, attributes:boldAttrs as [NSAttributedString.Key:AnyObject])
        
        let lightAttr = [NSAttributedString.Key.font : UIFont.appThemeFontWithSize(fontSzie) as AnyObject]
        let finalAttributedText = NSMutableAttributedString(string:preBoldText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        let postText = NSMutableAttributedString(string:postBoldText, attributes:lightAttr as [NSAttributedString.Key:AnyObject])
        
        finalAttributedText.append(attributedString)
        finalAttributedText.append(postText)
        
        return finalAttributedText
    }

    func safelyLimitedTo(length n: Int)->String {
        if (self.count <= n) { return self }
        return String( Array(self).prefix(upTo: n) )
    }
    
    func grouping(every groupSize: Int, with separator: Character) -> String {
        let cleanedUpCopy = replacingOccurrences(of: String(separator), with: "")
        return String(cleanedUpCopy.enumerated().map() {
            $0.offset % groupSize == 0 ? [separator, $0.element] : [$0.element]
            }.joined().dropFirst())
    }
    
    var htmlToAttributedString: NSMutableAttributedString? {
        guard let data = data(using: .utf8) else { return NSMutableAttributedString() }
        do {
            let tt = try NSMutableAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding:String.Encoding.utf8.rawValue], documentAttributes: nil)
            //tt.addAttribute(NSAttributedStringKey.font, value: UIFont.appThemeFontWithSize(16.0), range: NSMakeRange(0, tt.length))
            return tt
            
        } catch {
            return NSMutableAttributedString()
        }
    }
    
    var htmlToString: String {
        return htmlToAttributedString?.string ?? ""
    }
}
