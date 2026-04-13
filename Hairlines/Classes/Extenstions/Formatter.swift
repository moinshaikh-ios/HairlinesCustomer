//
//  Formatter+VT.swift
//  Help Connect
//
//  Created by Umair Afzal on 12/01/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import Foundation

extension Formatter {
    static let monthMedium: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLL"
        return formatter
    }()
    static let hour12: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h"
        return formatter
    }()
    static let hour24: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH"
        return formatter
    }()
    static let minute0x: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "mm"
        return formatter
    }()
    static let amPM: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "a"
        return formatter
    }()
    static let dayOfMonth: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter
    }()
    static let dayOfWeek: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()
    
}

extension DateFormatter {
    
    func changeFormate(isTweleveHours:Bool = true) {
        if(isTweleveHours){
            let twelveHourLocale = Locale(identifier: "en_US_POSIX")
            self.locale = twelveHourLocale
        }else{
            let twelveHourLocale = Locale(identifier: "en_GB")
            self.locale = twelveHourLocale
        }
       
    }
}
