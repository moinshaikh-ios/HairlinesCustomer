//
//  Services.swift
//  TradesMen
//
//  Created by Umer mac on 28/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

typealias ServicesCompletionHandler = (_ result: Services, _ error: NSError?) -> Void

class Services: Mappable {
    
    var services = [Service]()
    var serviceTypes = [Service]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        services    <- map["servicesList"]
        serviceTypes    <- map["serviceTypes"]
    }
    
    func getAllServices(viewController: UIViewController, completionBlock: @escaping ServicesCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getAllServices { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Services>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}


class Service: Mappable {
    
    var id = ""
    var serviceImage = ""
    var serviceDescription = ""
    var serviceName = ""
    var serviceHourlyRate: Float = 0.0
    var subServices = [SubService]()
    
    var serviceTypeName = ""
    var serviceTypeDescription = ""
    var serviceTypeImage = ""
    
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                  <- map["_id"]
        serviceImage        <- map["serviceImage"]
        serviceDescription  <- map["serviceDescription"]
        serviceName         <- map["serviceName"]
        serviceHourlyRate   <- map["serviceHourlyRate"]
        subServices         <- map["subServices"]
        
        serviceTypeName                 <- map["serviceTypeName"]
        serviceTypeDescription         <- map["serviceTypeDescription"]
        serviceTypeImage                <- map["serviceTypeImage"]
    }
    
}

class SubService: Mappable {
    
    var id = ""
    var subServiceName = ""
    var subServiceImage = ""
    var serviceDescription = ""
    var serviceName = ""
    var serviceId = ""
    var serviceInfo = [SubServiceInfo]()
    var isSelected = false
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                  <- map["_id"]
        subServiceName          <- map["subServiceName"]
        subServiceImage        <- map["subServiceImage"]
        serviceDescription  <- map["subServiceDescription"]
        serviceName         <- map["subServiceName"]
        serviceId           <- map["serviceId"]
        serviceInfo         <- map["subServiceInfo"]
    }
    
}

class SubServiceInfo: Mappable {
    
    var id = ""
    var description = ""
    var duration = 0
    var hasDuration = false
    var durationUnit  = ""
    var name = ""
    var subServiceId = ""
    
    var isSelected = false
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                 <- map["_id"]
        description        <- map["description"]
        duration           <- map["duration"]
        hasDuration        <- map["hasDuration"]
        durationUnit       <- map["durationUnit"]
        name               <- map["name"]
        subServiceId       <- map["subServiceId"]
    }
}
