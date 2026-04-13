//
//  Double.swift
//  PamperMoi
//
//  Created by Umair Afzal on 22/03/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import Foundation

extension Double {
    
    func timeStringFromUnixTime(dateFormatter: DateFormatter, deviderValue: Double = 1) -> String {
        let date = Date(timeIntervalSince1970: self/deviderValue)
        return dateFormatter.string(from: date)
    }
    
    func stringFormateWithMinusSymbol(withCurrency : Bool = true) -> String {
        
        if withCurrency {
            return "- $" + String(format: "%.2f", self)
        } else {
            return String(format: "%.2f", self)
        }
    }
    
    func stringFormate(withCurrency : Bool = true) -> String {
        
        if withCurrency {
            return "$ " + String(format: "%.2f", self)
        } else {
            return String(format: "%.2f", self)
        }
    }
}


extension Float {
    
    func stringFormate(withCurrency : Bool = true) -> String {
        
        if withCurrency {
            return "$ " + String(format: "%.2f", self)
        } else {
            return String(format: "%.2f", self)
        }
    }
    
    func stringFormateMinus(withCurrency : Bool = true) -> String {
        
        if withCurrency {
            return "-$ " + String(format: "%.2f", self)
        } else {
            return "-" + String(format: "%.2f", self)
        }
    }
}
