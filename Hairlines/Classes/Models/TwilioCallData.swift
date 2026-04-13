//
//  TwilioCallData.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 04/01/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import Foundation
import ObjectMapper

class TwillioCallData: Mappable {
    
    var callerProfileImage: String?
    var callerName: String?
    
    required init?(map: Map) {
        
    }
    
    init(callerName: String, callerProfileImage: String ) {
        self.callerName = callerName
        self.callerProfileImage = callerProfileImage
    }
    
    func mapping(map: Map) {
        callerName          <- map["name"]
        callerProfileImage  <- map["profileImage"]
    }
}
