//
//  SocketData.swift
//  B4 Driver
//
//  Created by Mac on 25/10/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import Foundation
import ObjectMapper

class NotificationsData: Mappable {
    
    var alert = ""
    var packageId = ""
    var type = ""
    var message = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        alert           <- map["alert"]
        packageId       <- map["resource.packageId"]
        message         <- map["resource.message"]
        type            <- map["type"]
    }
}


class regionModel: Mappable {
    
    var isLocationAllowed = false
    var allowedLocations = [RegionSubModel]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        isLocationAllowed  <- map["isLocationAllowed"]
        allowedLocations   <- map["allowedLocations"]
    }
    
    
    
}

class RegionSubModel : Mappable {
   
    
     var locationName = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        locationName  <- map["locationName"]
    }
    
}
