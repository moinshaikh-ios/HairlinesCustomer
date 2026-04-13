//
//  Route.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 12/06/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import Foundation
import ObjectMapper

class Route: Mappable {
    
    var routes = [Routes]()
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        routes                <- map["routes"]
    }
}

class Routes: Mappable {
    
    var legs = [Legs]()
    var polyline = Mapper<Polyline>().map(JSON: [:])!
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        legs                <- map["legs"]
        polyline            <- map["overview_polyline"]
    }
}

class Legs: Mappable {
    
    var text = ""
    var value = 0.0
    var durationText = ""
    var durationValue = 0.0
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        text                <- map["distance.text"]
        value               <- map["distance.value"]
        durationText        <- map["duration.text"]
        durationValue       <- map["duration.value"]
    }
}

class Polyline: Mappable {
    
    var points = ""
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        points                <- map["points"]
    }
}


////////////////////////////////temp model//////////////////////////////////

//class JobDetail: Mappable {
//
//    var jobId = ""
//    var spJobStatus = 0
//    var serviceName = ""
//    var serviceImage = ""
//    var serviceDescription = ""
//    var specialInstruction = ""
//    var streetAddress = ""
//    var city = ""
//    var state = ""
//    var workDescription = ""
//    var userProfileId = ""
//    var userName = ""
//    var userPhoneNumber = ""
//    var userProfileImage = ""
//    var userAvgRating:Float = 0.0
//    var jobScheduleTime : Double = 0
//    var jobStartTime : Double = 0
//    var isJobStart = true
//    var pickupLatitude = 0.0
//    var pickupLongitude = 0.0
//    var dropOffLatitude = 0.0
//    var dropOffLongitude = 0.0
//    var jobPauseStartTiming = 0
//    var costBreakDown = Mapper<CostBreakDown>().map(JSONObject: [:])!
//    var totalAmount: Float = 0.0
//    var jobHourlyRate: Float = 0.0
//    var jobDuration: Float = 0.0
//    var messageCount = 0
//
//    required init?(map: Map) {
//    }
//
//    func mapping(map: Map) {
//        jobId               <- map["jobId"]
//        serviceName         <- map["serviceName"]
//        serviceImage        <- map["serviceImage"]
//        serviceDescription  <- map["serviceDescription"]
//        specialInstruction  <- map["specialInstruction"]
//        streetAddress       <- map["jobAddress.streetAddress"]
//        city                <- map["jobAddress.city"]
//        state               <- map["jobAddress.state"]
//        workDescription     <- map["workDescription"]
//        userProfileId       <- map["userProfileId"]
//        userName            <- map["name"]
//        userProfileImage    <- map["profileImage"]
//        userPhoneNumber     <- map["userPhoneNumber"]
//        userAvgRating       <- map["avgRating"]
//        jobScheduleTime     <- map["jobScheduleTime"]
//        jobStartTime        <- map["jobStartTime"]
//        isJobStart          <- map["isJobStart"]
//        totalAmount         <- map["totalAmount"]
//        spJobStatus         <- map["spJobStatus"]
//        pickupLatitude      <- map["pickupLatitude"]
//        pickupLongitude     <- map["pickupLongitude"]
//        dropOffLatitude     <- map["dropOffLatitude"]
//        dropOffLongitude    <- map["dropOffLongitude"]
//        jobPauseStartTiming <- map["jobPauseStartTiming"]
//        costBreakDown       <- map["costBreakDown"]
//        totalAmount         <- map["totalAmount"]
//        messageCount        <- map["messageCount"]
//    }
//
////    func getJobDetails(viewController: UIViewController, jobId: String ,completionBlock: @escaping JobDetailCompletionHandler) {
////        Utility.showLoading(viewController: viewController)
////
////        APIClient.shared.getJobDetail(jobId: jobId) { (result, error) in
////
////            Utility.hideLoading(viewController: viewController)
////
////            if error != nil {
////                error?.showErrorBelowNavigation(viewController: viewController)
////                completionBlock(self, error)
////
////            } else {
////
////                if let data = Mapper<JobDetail>().map(JSONObject: result) {
////                    completionBlock(data, nil)
////                }
////            }
////        }
////    }
//}
//
//class CostBreakDown: Mappable {
//
//    var totalAmount: Float = 0.0
//    var totalJobAmount: Float = 0.0
//    var serviceCharges: Float = 0.0
//    var totalLineItemAmount: Float = 0.0
//    var discountAmount: Float = 0.0
//    var serviceName = ""
//    var currency = "£"
//    var lineItems = [Item]()
//
//    required init?(map: Map) {
//    }
//
//    func mapping(map: Map) {
//        totalAmount         <- map["totalAmount"]
//        totalJobAmount      <- map["totalJobAmount"]
//        serviceCharges      <- map["serviceCharges"]
//        totalLineItemAmount <- map["totalLineItemAmount"]
//        discountAmount      <- map["discountAmount"]
//        serviceName         <- map["serviceName"]
//        lineItems           <- map["lineItems"]
//        currency            <- map["currency"]
//    }
//}
//
//
//class Item: Mappable {
//
//    var id = ""
//    var itemName = ""
//    var itemQuantity = 0
//    var itemPrice: Float = 0.0
//    var isSelected = false
//
//    required init?(map: Map) {
//    }
//
//    func mapping(map: Map) {
//        id              <- map["_id"]
//        itemName        <- map["itemName"]
//        itemQuantity    <- map["itemQuantity"]
//        itemPrice       <- map["itemPrice"]
//    }
//}

//////////////////////////////////temp model///////////////////////////////
