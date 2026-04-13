//
//  SPList.swift
//  TradesMen
//
//  Created by Umer mac on 07/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper


typealias SPListCompletionHandler = (_ result: SPList, _ error: NSError?) -> Void

class SPList: Mappable {
    
    var spList = [SP]()
    var totalCount = 0
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        spList       <- map["spResultArray"]
        totalCount   <- map["totalCount"]
    }
    
    func getSPList(viewController: UIViewController, offset: Int, type: Int, completionBlock: @escaping SPListCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getSPList(offset: offset, type: type) { (result, error) in
            
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<SPList>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}



class SP: Mappable {
    
    var id = ""
    var userId = "" // will be purge after backend comfermation
    var name = ""
    var profileImage = ""
    var avgRating = 0.0
    var currency = ""
    var latitude:Double = 0.0
    var longitude:Double = 0.0
    var distanceAway = ""
    var spJobCompletedCount = 0
    var serviceHourRate = 0.0
    var isSelected = false
    
    var numberOfEmployees = 0
    var jobsDone = 0
    var spPrimaryAddress = ""
    var spCity = ""
    var spState = ""
    var spCountry = ""
    var provideServiceInPremisis = false
    var provideServiceInUserPremisis = false
    var permanentAddressLat:Double = 0.0
    var permanentAddressLong:Double = 0.0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                  <- map["_id"]
        userId              <- map["userId"]
        profileImage        <- map["profileImage"]
        avgRating           <- map["avgRating"]
        name                <- map["name"]
        currency            <- map["currency"]
        latitude            <- map["latitude"]
        longitude           <- map["longitude"]
        
        serviceHourRate     <- map["subServiceTypeRate"]
        distanceAway        <- map["distanceAway"]
        spJobCompletedCount <- map["spJobCompletedCount"]
        jobsDone            <- map["jobsDone"]
        numberOfEmployees   <- map["numberOfWorkers"]
        spPrimaryAddress    <- map["primaryAddress"]
        spCity              <- map["city"]
        spState             <- map["state"]
        spCountry           <- map["country"]
        provideServiceInPremisis   <- map["provideServiceInPremises"]
        provideServiceInUserPremisis <- map["provideServiceInUserPremises"]
        permanentAddressLat     <- map["permanenetAddresslatitude"]
        permanentAddressLong    <- map["permanenetAddresslongitude"]
    }
}
