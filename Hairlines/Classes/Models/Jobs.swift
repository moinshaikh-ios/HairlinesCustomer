//
//  Jobs.swift
//  TradesMen
//
//  Created by Umer mac on 04/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper


typealias jobListCompletionHandler = (_ result: Jobs, _ error: NSError?) -> Void

class Jobs: Mappable {
    
    var jobList = [Job]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        jobList       <- map["jobList"]
    }
    
    func getJobs(viewController: UIViewController, listType:Int, offSet:Int ,completionBlock: @escaping jobListCompletionHandler) {
        Utility.showLoading(viewController: viewController)

        APIClient.shared.getJobs(listType: listType, offset: offSet) { (result, error) in

            Utility.hideLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {

                if let data = Mapper<Jobs>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}



class Job: Mappable {
    
    var id = ""
    var userId = ""
    var spJobStatus = 0
    var jobStartTime = 0.0
    var currency = ""
    var primaryAddress = ""
    var serviceName = ""
    var serviceImage = ""
    var spProfileId = ""
    var avgRating = 0.0
    var name = ""
    var serviceHourlyRate: Float = 0.0
    var JobIdIdentifier = ""
    var provideServiceInPremises = false
    var provideServiceInUserPremises = false
    var totalAmount: Float = 0.0
    var subServiceTypeRate: Float = 0.0
    var costBreakDown = Mapper<CostBreakDown>().map(JSONObject: [:])!
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                  <- map["_id"]
        userId              <- map["userId"]
        spJobStatus         <- map["spJobStatus"]
        jobStartTime        <- map["jobStartTime"]
        currency            <- map["currency"]
        primaryAddress      <- map["primaryAddress"]
        serviceName         <- map["serviceName"]
        serviceImage        <- map["serviceImage"]
        spProfileId         <- map["spProfileId"]
        avgRating           <- map["avgRating"]
        name                <- map["name"]
        serviceHourlyRate   <- map["subServiceTypeRate"]
        JobIdIdentifier     <- map["JobIdIdentifier"]
        provideServiceInPremises <- map["provideServiceInPremises"]
        provideServiceInUserPremises <- map["provideServiceInUserPremises"]
        costBreakDown                    <- map["jobAmount"]
        totalAmount             <- map["totalAmount"]
        subServiceTypeRate      <- map["subServiceTypeRate"]
    }
}
