//
//  File.swift
//  Boon4
//
//  Created by Mac on 18/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import Foundation
import UIKit
import CoreLocation
import ObjectMapper

//typealias SPRatingsCompletionHandler = (_ result: Ratings, _ error: NSError?) -> Void

final class User: NSObject , CLLocationManagerDelegate {
    
    // Can't init its singleton
    private override init() {
        super.init()
        
        ///if UserDefaults.standard.bool(forKey: kGetLocationIfNotSet) == false {
        
            locationManager.delegate = self
        ///}
    }
    
    // MARK: Shared Instance
    
    ///static let shared = User()
    private static var privateShared : User?
    
    static let shared: User = {
        
        guard let shareInstence = privateShared else {
            privateShared = User()
            return privateShared!
        }
        return shareInstence
    }()
    
    class func destroy() {
        privateShared = nil
    }
    
    var languageCode = ""
    var lastLanguageUpdatedTime = 0
    
    var isLoggedIn = false
    
    var locationManager = CLLocationManager()
    var lastLocation = CLLocationCoordinate2D()
    var address = ""
    var city = ""
    var state = ""
    var country = ""
    var countryCode = ""
    var streetAddressLine1 = ""
    var streetAddressLine2 = ""
    
    var deviceToken = "88E37531007D7BDEDA50CC55BA49098A37D81C83FAC37F73F554883C5B8151D9"
    var id = ""
    var userAccountId = ""
    var firstName = ""
    var lastName = ""
    var name = ""
    var profileImage = ""
    var userType = ""
    var isBlocked = false
    var email = ""
    var isEmailUpdate = false
    var phoneCode = ""
    var phoneNumber = ""
    var avgRating = 0.0
    var isSigningUpFromPackage = false
    var accountType: Int = 0
    var companyName = ""
    var companyRegistrationNumber = ""
    var SelectedSizeRow = 0
    var isFirstLaunchAfterKill = false
    var isChatingWithId = ""
    var referralCode = ""
    var notificationBadge = 0
    var isHomeOnceTapped = false
    var isFromPush = false
    var iosUserAppUrl = ""
    var iosRiderAppUrl = ""
    var androidUserAppUrl = ""
    var androidRiderAppUrl = ""
    
    var termsDescription = ""
    var privacyDescription = ""
    
    var permanentAddress = ""
    
    // Promo Code
    var selectedPromoCode : PromoCode?
    
    var filters = Mapper<Filter>().map(JSON: [:])!
    var orignalFilters = Mapper<Filter>().map(JSON: [:])!
    
    var getLocationIfNotSet = true
    
    
    
//    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {

        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()

            if let location = manager.location {
                locationManager = manager
                lastLocation = location.coordinate

                Utility.reverseGeocodeCoordinate(coordinate: lastLocation) { (address, state, city, country,error) in
                    User.shared.address = address
                    User.shared.state = state
                    User.shared.city = city
                    User.shared.country = country
                    User.shared.streetAddressLine1 = ""
                    User.shared.streetAddressLine2 = ""
                }
            }

        } else {
            locationManager.requestWhenInUseAuthorization()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        if let location = manager.location {
            locationManager.stopUpdatingLocation()
            locationManager = manager
            locationManager.stopUpdatingLocation()
            lastLocation = location.coordinate

            Utility.reverseGeocodeCoordinate(coordinate: lastLocation) { (address, state, city, country,error) in
                
                if error == nil {
                    let comp = address.components(separatedBy: ",")
                    User.shared.address = comp.count >= 2 ? "\(comp[0]), \(comp[1])" : address
                    User.shared.state = state
                    User.shared.city = city
                    User.shared.country = country
                    User.shared.streetAddressLine1 = ""
                    User.shared.streetAddressLine2 = ""
                }
            }
        }
    }
}

final class ValidationMessages {
    
    // Can't init its singleton
    private init() { }
    
    // MARK: Shared Instance
    
    static let shared = ValidationMessages()
    
    var errorEmptyEmail = ""
    var errorInvalidEmail = ""
    var errorEmptyFirstName = ""
    var errorEmptyLastName = ""
    var errorEmptyPassword = ""
    var errorEmptyPhone = ""
    var errorEmptyProfileImage = ""
    var errorPasswordLength = ""
    var errorTermsAndConditions = ""
    
    var errorEmptyNewPassword = ""
    var errorEmptyConfirmPassword = ""
    var errorPasswordMatched = ""
    var errorEmptyCurrentPassword = ""
    
    var errorEmptyCompanyName = ""
    var errorEmptyRegistrationNumber = ""
    var errorEmptyLogoImage = ""
    var errorEmptyName = ""
    var errorPrimaryAddress = ""
    var errorSecondryAddress = ""
}


 class UserPushNotitfication: NSObject, Mappable {
    
    var appTitle = ""
    var message = ""
    var jobId = ""
    var type = ""
    var latitude = 0.0
    var longitude = 0.0
    var bearing = 0.0
    var name = ""
    var avgRating: Float = 0.0
    var profileImage = ""
    var spProfileId = ""
    var image = ""
    var spName = ""
    var gratuities = [Int]()
    
    
    var completeJobName = ""
    var completeJobAvgRating: Float = 0.0
    var completeJobProfileImage = ""
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        
        appTitle          <- map["resource.appTitle"]
        jobId             <- map["resource.jobId"]
        message           <- map["resource.message"]
        latitude          <- map["resource.latitude"]
        longitude         <- map["resource.longitude"]
        bearing           <- map["resource.bearing"]
        type              <- map["type"]
        name              <- map["resource.spData.name"]
        avgRating         <- map["resource.spData.avgRating"]
        profileImage      <- map["resource.spData.profileImage"]
        spProfileId       <- map["resource.spProfileId"]
        gratuities        <- map["gratuity"]
        image              <- map["resource.receiverName"]
        spName             <- map["resource.receiverImage"]
        
        
        
        completeJobName              <- map["resource.name"]
        completeJobAvgRating         <- map["resource.avgRating"]
        completeJobProfileImage      <- map["resource.profileImage"]
        
    }
}


class TimeZoneData: Mappable {
    
    var dstOffset = 0
    var rawOffset = 0
    var status = ""
    var timeZoneId = ""
    var timeZoneName = ""
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        dstOffset           <- map["dstOffset"]
        rawOffset           <- map["rawOffset"]
        status              <- map["status"]
        timeZoneId          <- map["timeZoneId"]
        timeZoneName        <- map["timeZoneName"]
    }
}

class AppVersion: Mappable {
    
    var isUpdateRequired = false
    var forcefullyUpdateRequired = false
    var iosUserAppUrl = ""
    var iosRiderAppUrl = ""
    var androidUserAppUrl = ""
    var androidRiderAppUrl = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        isUpdateRequired         <- map["isUpdateRequired"]
        forcefullyUpdateRequired <- map["forcefullyUpdateRequired"]
        iosUserAppUrl            <- map["url.iosUserAppUrl"]
        iosRiderAppUrl           <- map["url.iosRiderAppUrl"]
        androidUserAppUrl        <- map["url.androidUserAppUrl"]
        androidRiderAppUrl       <- map["url.androidRiderAppUrl"]
    }
}

//class Ratings: Mappable {
//    var ratings = [Rating]()
//
//    required init?(map: Map) {
//    }
//
//    func mapping(map: Map) {
//        ratings     <- map["overAllRating"]
//    }
//
//    func getSPRatings(SPId: String, offset:Int ,viewController: UIViewController ,completionBlock: @escaping SPRatingsCompletionHandler) {
//        Utility.showListLoading(viewController: viewController)
//
//        APIClient.shared.getSPRatings(spId: SPId,offset: offset) { (result, error) in
//
//            Utility.hideListLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//                if let data = Mapper<Ratings>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//}

class TermsCondition: Mappable {
    
    var isPrivacyPolicyUpdated = false
    var isTermAndConditionUpdated = false
    var privacyPolicyId = ""
    var privacyPolicyDescription = ""
    var privacyPolicyVersion = 0
    var termAndConditionId = ""
    var termAndConditionDescription = ""
    var termAndConditionVersion = 0

    required init?(map: Map) {
    }

    func mapping(map: Map) {
        isPrivacyPolicyUpdated      <- map["isPrivacyPolicyUpdated"]
        isTermAndConditionUpdated   <- map["isTermAndConditionUpdated"]
        privacyPolicyId             <- map["privacyPolicy._id"]
        privacyPolicyDescription    <- map["privacyPolicy.description"]
        privacyPolicyVersion        <- map["privacyPolicy.privacyPolicyVersion"]
        termAndConditionId          <- map["termAndCondition._id"]
        termAndConditionDescription <- map["termAndCondition.description"]
        termAndConditionVersion     <- map["termAndCondition.termAndConditionVersion"]
    }
}

class PromoLocalModel: NSObject, NSCoding {
    
    var promCode = Mapper<PromoCode>().map(JSONObject: [:])!
    
    override init() {
    }
    
    required init(coder decoder: NSCoder) {
        self.promCode = decoder.containsValue(forKey: "promCode") ? decoder.decodeObject(forKey: "promCode") as! PromoCode : Mapper<PromoCode>().map(JSONObject: [:])!
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(promCode, forKey: "promCode")
    }
}
