//
//  Members.swift
//  Hairlines
//
//  Created by Akbar Khan on 23/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import Foundation
import ObjectMapper


class MembersFound: Mappable {
    
    var membersFound = [Member]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        membersFound                  <- map["membersFound"]
    }
    
}



class Member: Mappable {
    
    var id = ""
    var memberFirstName = ""
    var memberLastName = ""
    var memberAge = 0
    var memberRelation = ""
    var memberHealth = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                  <- map["_id"]
        memberFirstName                  <- map["firstName"]
        memberLastName                  <- map["lastName"]
        memberAge                  <- map["age"]
        memberRelation                  <- map["relation"]
        memberHealth                  <- map["health"]
        
    }
    
}
