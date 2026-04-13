//
//  JobDetails.swift
//  TradesMen
//
//  Created by Umer mac on 04/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

typealias JobDetailCompletionHandler = (_ result: JobDetail, _ error: NSError?) -> Void

class JobDetail: Mappable {
    
    var subServiceId = ""
    
    var jobId = ""
    var serviceName = ""
    var serviceImage = ""
    var serviceId = ""
    var subserviceTypeId = ""
    var serviceDescription = ""
    var specialInstruction = ""
    var workDescription = ""
    var expectedJobStartTime : Double = 0
    var spProfileId = ""
    var name = ""
    var phoneNumber = ""
    var profileImage = ""
    var avgRating:Float = 0.0
    var currency = ""
    var spJobStatus = 0
    var primaryAddress = ""
    var streetAddressLine1 = ""
    var streetAddressLine2 = ""
    var city = ""
    var state = ""
    var country = ""
    var destinationLat = 0.0
    var destinationLong = 0.0
    
    var workerLat = 0.0
    var workerLong = 0.0
    var isUserRatingScreenShown = false
    var isUserRated = false

    var costBreakDown = Mapper<CostBreakDown>().map(JSONObject: [:])!
    var totalAmount: Float = 0.0
    var messageCount = 0
    
    var statusArray = [StatusModel]()
    var routeLocation = [RouteLocation]()
    
    var isJobStart = false
    var jobStartTime: Double = 0
    var jobScheduleTime: Double = 0
    var jobPauseStartTiming = 0
    var jobElapsedTime : Int = 0
    var gratuities:[Int] = []
    var provideServiceInPremises = false
    var provideServiceInUserPremises = false
    var stylePreferenceImage = ""
    
    var referenceImages = [String]()
    
    var spTwilioUserId = ""
    var serviceHourlyRate: Float = 0.0
    var subServiceTypeRate: Float = 0.0
    
    var bookingType = 0
    var memberId = ""
    var isJobConsultant = false
    var isJobOfferedFor = 0
    
    
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        
        referenceImages         <- map["referenceImages"]
        
        
        isJobConsultant         <- map["isJobConsultant"]
        
        subServiceId            <- map["subServiceId"]
        memberId                <- map["memberId"]
        
        jobId                   <- map["jobId"]
        serviceName             <- map["serviceName"]
        serviceImage            <- map["serviceImage"]
        serviceId               <- map["serviceId"]
        subserviceTypeId        <- map["subServiceTypeId._id"]
        serviceDescription      <- map["serviceDescription"]
        specialInstruction      <- map["specialInstruction"]
        workDescription         <- map["workDescription"]
        expectedJobStartTime    <- map["expectedJobStartTime"]
        spProfileId             <- map["spProfileId"]
        name                    <- map["name"]
        profileImage            <- map["profileImage"]
        phoneNumber             <- map["phoneNumber"]
        avgRating               <- map["avgRating"]
        
        currency                 <- map["currency"]
        spJobStatus              <- map["spJobStatus"]
        
        primaryAddress           <- map["jobAddress.primaryAddress"]
        streetAddressLine1       <- map["jobAddress.streetAddressLine1"]
        streetAddressLine2       <- map["jobAddress.streetAddressLine2"]
        city                     <- map["jobAddress.city"]
        state                    <- map["jobAddress.state"]
        country                  <- map["jobAddress.country"]
        destinationLat           <- map["jobAddress.latitude"]
        destinationLong          <- map["jobAddress.longitude"]
        
        workerLat                <- map["latitude"]
        workerLong               <- map["longitude"]
        
        isUserRated              <- map["isUserRated"]
        isUserRatingScreenShown  <- map["isUserRatingScreenShown"]
        statusArray              <- map["statusArray"]
        
        totalAmount             <- map["totalAmount"]
        costBreakDown           <- map["costBreakDown"]
        routeLocation           <- map["routeLocation"]
        messageCount            <- map["messageCount"]
        isJobStart              <- map["isJobStart"]
        jobStartTime            <- map["jobStartTime"]
        jobScheduleTime         <- map["jobScheduleTime"]
        jobPauseStartTiming     <- map["jobPauseStartTiming"]
        jobElapsedTime          <- map["jobElapsedTime"]
        gratuities              <- map["gratuity"]
        provideServiceInPremises <- map["provideServiceInPremises"]
        provideServiceInUserPremises <- map["provideServiceInUserPremises"]
        stylePreferenceImage   <-  map["stylePreferenceImage"]
        spTwilioUserId          <- map["spTwilioUserId"]
        serviceHourlyRate   <- map["serviceHourlyRate"]
        subServiceTypeRate  <- map["subServiceTypeRate"]
        bookingType         <- map ["bookingType"]
        isJobOfferedFor     <- map ["isJobOfferedFor"]
        print(gratuities)
    }
    
    func getJobDetails(viewController: UIViewController, jobId: String ,completionBlock: @escaping JobDetailCompletionHandler) {
        Utility.showLoading(viewController: viewController)

        APIClient.shared.getJobDetail(jobId: jobId) { (result, error) in

            Utility.hideLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {

                if let data = Mapper<JobDetail>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class StatusModel: Mappable {
    var spStatus = 0
    var jobTime = 0.0
    var description = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        spStatus     <- map["spStatus"]
        jobTime      <- map["jobTime"]
        description  <- map["description"]
    }
}

class RouteLocation: Mappable {
    var latitude = 0.0
    var longitude = 0.0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        latitude     <- map["latitude"]
        longitude    <- map["longitude"]
    }
}

class ServicesList: Mappable {
    var subServiceId: SubServiceId?
    var subServiceCharges: Float?

      required init?(map: Map) {

      }

      func mapping(map: Map) {
          subServiceId <- map["subServiceId"]
          subServiceCharges <- map["subServiceCharges"]
      }
}

class SubServiceId: Mappable {
    var id: String?
    var status: Int?
    var subServiceImage: String?
    var isArchive: Bool?
    var subServiceCommision: Int?
    var subServiceCharges: Int?
    var subServiceDescription: String?
    var subServiceName: String?
    var estimatedJobTime: Int?
    var serviceId: ServiceId?

    required init?(map: Map) {

    }

    func mapping(map: Map) {
        id <- map["_id"]
        status <- map["status"]
        subServiceImage <- map["subServiceImage"]
        isArchive <- map["isArchive"]
        subServiceCommision <- map["subServiceCommision"]
        subServiceCharges <- map["subServiceCharges"]
        subServiceDescription <- map["subServiceDescription"]
        subServiceName <- map["subServiceName"]
        estimatedJobTime <- map["estimatedJobTime"]
        serviceId <- map["serviceId"]
    }
}
class ServiceId: Mappable {
    var id: String?
    var serviceImage: String?
    var status: Int?
    var isArchive: Bool?
    var serviceDescription: String?
    var serviceName: String?

    required init?(map: Map) {

    }

    func mapping(map: Map) {
        id <- map["_id"]
        serviceImage <- map["serviceImage"]
        status <- map["status"]
        isArchive <- map["isArchive"]
        serviceDescription <- map["serviceDescription"]
        serviceName <- map["serviceName"]
    }
}
class CostBreakDown: Mappable {
    
    var totalAmount: Float = 0.0
    var totalJobAmount: Float = 0.0
    var serviceCharges: Float = 0.0
    var totalLineItemAmount: Float = 0.0
    var discountAmount: Float = 0.0
    var referralDiscount: Float = 0.0
    var serviceName = [ServicesList]()
    var currency = "$"
    var totalHoursSpent = 0
    var totalMinutesSpent = 0
    var serviceHourlyRate: Float = 0.0
    var lineItems = [Item]()
    var cenclationCharges:Float = 0.0
    var gratuity = 0.0
    var walletAmount = 0.0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        totalAmount         <- map["totalAmount"]
        totalJobAmount      <- map["serviceRate"]
        serviceCharges      <- map["serviceChargesAmmount"]
        totalLineItemAmount <- map["lineItemsTotalAmount"]
        discountAmount      <- map["discountAmount"]
        referralDiscount    <- map["referralAmount"]
        ///serviceName         <- map["servicePlanName"]
        serviceName         <- map["serviceName"]
        lineItems           <- map["lineItems"]
//        currency            <- map["currency"]
        serviceHourlyRate   <- map["serviceHourlyRate"]
        totalHoursSpent     <- map["totalHoursSpent"]
        totalMinutesSpent   <- map["totalMinutesSpent"]
        cenclationCharges   <- map["cancellationAmount"]
        gratuity            <- map["gratuity"]
        walletAmount        <- map["walletAmount"]
    }
}

class Item: Mappable {
    
    var id = ""
    var itemName = ""
    var itemQuantity = 0
    var itemPrice: Float = 0.0
    var isSelected = false
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id              <- map["_id"]
        itemName        <- map["itemName"]
        itemQuantity    <- map["itemQuantity"]
        itemPrice       <- map["itemPrice"]
    }
}

class EstCostBreakDown: Mappable {
    
    var totalAmount : Float = 0.0
    var serviceCharges : Float = 0.0
    var discountAmount : Float = 0.0
    var serviceHourlyRate: Float = 0.0
    var totalJobAmount : Float = 0.0
    var currency = ""
    var totalHoursSpent = 0
    var totalMinutesSpent = 0
    var serviceName = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        totalAmount       <- map["totalAmount"]
        serviceCharges    <- map["serviceCharges"]
        discountAmount    <- map["discountAmount"]
        serviceHourlyRate <- map["serviceHourlyRate"]
        totalJobAmount    <- map["totalJobAmount"]
        currency          <- map["currency"]
        totalHoursSpent   <- map["totalHoursSpent"]
        totalMinutesSpent <- map["totalMinutesSpent"]
        serviceName       <- map["serviceName"]
    }
}

