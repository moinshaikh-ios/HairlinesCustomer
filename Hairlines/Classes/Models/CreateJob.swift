//
//  CreateJob.swift
//  TradesMen
//
//  Created by Umer mac on 07/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

final class CreateJob: NSObject {
    
    private override init() {
        super.init()
    }
    
    private static var sharedObject: CreateJob?
    
    class func shared() -> CreateJob { // change class to final to prevent override
        guard let uwShared = sharedObject else {
            sharedObject = CreateJob()
            return sharedObject!
        }
        return uwShared
    }
    
    
    var primaryAddress = ""
    var streetAddressLine1 = ""
    var streetAddressLine2 = ""
    var latitude = 0.0
    var longitude = 0.0
    var city = ""
    var state = ""
    var country = ""
    
    var serviceId = ""
    var serviceName = ""
    var servicesName = ""
    var servicesDescription = ""
    var serviceImage = ""
    var serviceHourlyRate: Float = 0.0
    
    var serviceTypeId = ""
    var serviceTypeName = ""
    var serviceTypeDescription = ""
    var serviceTypeImage = ""
    
    var subServiceTypeId = ""
    
    var memberId = ""
    var facilityTypeId = ""
    var facilitySqFtId = ""
    var serviceFor = 0
    
    
    var bookingType = 0
    
    var weekDay = 0
    var timeZone = ""
    
    var isJobOfferedFor = 0
    
    var barberGender = -1
    var isFilterApplied = false
    var minRating = 0.0
    var maxRating = 5.0
    var distance = 0
    
    
    var subServiceTypeRate: Float = 0.0
    
    var subServiceId = ""
    var subServiceName = ""
    
    var shouldReloadWorkerList = false
    
    var worker = Mapper<SP>().map(JSONObject: [:])!
    var merchantId = ""
    var descriptionText = ""
    var isJObDurationSure = false
    var jobDuration = 1.0
    var jobStartTime = 0.0
    var jobEndTime = 0.0
    var selectedSp:SP!
    var specialInstruction = ""
    var promoCode = ""
    
    var jobId = ""
    var atUserLocation = false
    var atSpLocation = false
    
    var stylePreferenceImage = ""
    var referenceImages = ""
    var isOldJob = false
    
    class func destroy() {
        sharedObject = nil
    }
    
    
    deinit {
        print("deinit singleton")
    }

}
