//
//  CountryCodes.swift
//  TradesMen
//
//  Created by Umer mac on 21/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

class CountryCodes: Mappable {
    
    var countryCodes = [CountryCode]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        
        countryCodes  <- map["countryCodes"]
    }
}

class CountryCode: Mappable {
    
    var id = ""
    var name = ""
    var countryCode = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        
        id            <- map["_id"]
        name          <- map["name"]
        countryCode   <- map["countryCode"]
    }
}
