//
//  APIClient.swift
//  MobInspire
//
//  Created by Umair Afzal on 19/06/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import UIKit
import GoogleMaps
import Alamofire
import ObjectMapper

class Connectivity {

    class var isConnectedToInternet:Bool {
        return NetworkReachabilityManager()!.isReachable
    }
}

let APIClientDefaultTimeOut = 40.0
let APIClientBaseURL = kBaseUrl

class APIClient: APIClientHandler {

    fileprivate var clientDateFormatter: DateFormatter
    var isConnectedToNetwork: Bool?

    static var shared: APIClient = {
        let baseURL = URL(string: APIClientBaseURL)
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIClientDefaultTimeOut

        let instance = APIClient(baseURL: baseURL!, configuration: configuration)

        return instance
    }()

    // MARK: - init methods

    override init(baseURL: URL, configuration: URLSessionConfiguration, delegate: SessionDelegate = SessionDelegate(), serverTrustPolicyManager: ServerTrustPolicyManager? = nil) {
        clientDateFormatter = DateFormatter()

        super.init(baseURL: baseURL, configuration: configuration, delegate: delegate, serverTrustPolicyManager: serverTrustPolicyManager)

        //        clientDateFormatter.timeZone = NSTimeZone(name: "UTC")
        clientDateFormatter.dateFormat = "yyyy-MM-dd" // Change it to desired date format to be used in All Apis
    }

    func resetApiClient() {
        let baseURL = URL(string: kBaseUrl + User.shared.languageCode)
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIClientDefaultTimeOut
        APIClient.shared = APIClient(baseURL: baseURL!, configuration: configuration)
    }

    // MARK: Helper methods

    func apiClientDateFormatter() -> DateFormatter {
        return clientDateFormatter.copy() as! DateFormatter
    }

    fileprivate func normalizeString(_ value: AnyObject?) -> String {
        return value == nil ? "" : value as! String
    }

    fileprivate func normalizeDate(_ date: Date?) -> String {
        return date == nil ? "" : clientDateFormatter.string(from: date!)
    }

    var isConnectedToInternet: Bool {
        return NetworkReachabilityManager()!.isReachable
    }

    // MARK: - SignIn / SignUp
    
    @discardableResult
    func signIn(withNumber phoneNumber: String, password: String ,countryCode: String, isSignUp: Bool, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
        
        
        if isSignUp {
            let serviceName = "sign-up/send-verification-code"
            let params =  ["countryCode": countryCode,"phoneNumber": phoneNumber, "userType": 1] as [String: AnyObject]
            return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
        } else {
            let serviceName = "sign-in"
            let params =  ["countryCode": countryCode,"phoneNumber": phoneNumber, "password": password, "userType": 1, "deviceToken": token, "deviceType": "ios"] as [String: AnyObject]
            return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
        }
        
        
        
        
    }
    
    @discardableResult
    func forgotPassword(withNumber phoneNumber: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        //let token = UserDefaults.standard.string(forKey: kDeviceToken) ?? User.shared.deviceToken
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
            let serviceName = "forgot-password"
            let params =  ["countryCode": "+1","phoneNumber": phoneNumber, "userType": 1, "deviceToken": token, "deviceType": "ios"] as [String: AnyObject]
            return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
        
    }
    
    
    
    
    @discardableResult
    func signUpGuest(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName =  "sign-up/guest"
    
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
        let params =  ["countryCode": "+1",
                       "phoneNumber": token,
                       "userType": 1,
                       "deviceToken": token,
                       "deviceType": "ios"
                       ] as [String: AnyObject]
        
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    
    @discardableResult
    func getAllCountryCodes(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "country/codes"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func verifyCode(withNumber phoneNumber: String ,countryCode: String, code:String, isSignUp: Bool,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = isSignUp ? "sign-up/verify-verification-code" : "sign-in/verify-verification-code"
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
              
        let params =  ["countryCode": countryCode,"phoneNumber": phoneNumber, "userType": 1, "deviceType": "ios", "deviceToken": token, "code":code] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func signInUsingFaceBook(withToken accessToken: String ,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "auth/facebook"
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
        let params =  ["access_token": accessToken,"userType": 1, "deviceType": "ios", "deviceToken": token] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    
    @discardableResult
    func appleSignup(firstName: String, lastName: String, email: String, appleId: String ,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "auth/apple"
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
        let params =  ["firstName": firstName,"lastName": lastName, "email": email, "appleId": appleId, "userType": 1, "deviceType": "ios", "deviceToken": token] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func addNumberUsingFB(withNumber countryCode:String, phoneNumber:String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "add-phoneNumber"
        let params =  ["countryCode": countryCode,"phoneNumber": phoneNumber, "userAccountId": User.shared.id, "userId": User.shared.id, "userType": 1] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func logOut(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "logout"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- SignUp Steps
    
    @discardableResult
    func addBasicInfo(withEmail email: String ,firstName: String, lastName: String, profileImageUrl:String, referralCode: String = "", isPhysicallyDisabled: Int, gender: String, dateOfBirth: Double,password:String,residanceName:String, instituteName:String ,residanceAddress:String,residanceStreetAddress:String,residanceLatitude:Double,residanceLongitude:Double , _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        var token = ""
        
        #if IOS_SIMULATOR
        
            token = User.shared.deviceToken
        #else
        
            token = UserDefaults.standard.string(forKey: kDeviceToken) ?? ""
        #endif
        
        let serviceName = "user/basic-info"
        let params =  ["countryCode": "+1","phoneNumber": User.shared.phoneNumber, "userType": 1,"deviceToken": token, "deviceType": "ios" , "email": email,"firstName": firstName, "lastName": lastName, "profileImageUrl": profileImageUrl, "referralCode": referralCode, "isPhysicallyDisabled": isPhysicallyDisabled,"gender":gender,"dateOfBirth":dateOfBirth,"password":password,"residanceName":residanceName,"instituteName":instituteName,"residanceAddress":residanceAddress,"residanceStreetAddress":residanceStreetAddress,"residanceLatitude":residanceLatitude, "residanceLongitude":residanceLongitude] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func addNewMember(firstName: String, lastName: String, isPhysicallyDisabled: Int, age: Int, relation: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/add-new-member"
        let params =  ["firstName": firstName, "lastName": lastName, "health": isPhysicallyDisabled,"age":age,"relation":relation] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    @discardableResult
    func updateNewMember(memberId: String, firstName: String, lastName: String, isPhysicallyDisabled: Int, age: Int, relation: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/update-member"
        let params =  ["memberId":memberId,"firstName": firstName, "lastName": lastName, "health": isPhysicallyDisabled,"age":age,"relation":relation] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getAllNewMembers(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-member"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Profile
    
    @discardableResult
    func getUserProfile(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-profile/"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getBadgeCount( _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "notification-count?userType=user"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    @discardableResult
    func updateUserProfile( firstName:String, lastName:String, profileImageUrl: String, isPhysicallyDisabled: Int, gender: String, dateOfBirth: Double,residanceName:String, instituteName:String ,residanceAddress:String,residanceStreetAddress:String,residanceLatitude:Double,residanceLongitude:Double,email:String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/edit-profile"
        let params =  ["firstName": firstName,
                       "lastName": lastName,
                       "profileImageUrl": profileImageUrl,
                       "isPhysicallyDisabled": isPhysicallyDisabled,
                       "gender":gender,
                       "dateOfBirth":dateOfBirth,
                       "residanceName":residanceName,
                       "instituteName":instituteName,
                       "residanceAddress":residanceAddress,
                       "residanceStreetAddress":residanceStreetAddress,
                       "residanceLatitude":residanceLatitude,
                       "residanceLongitude":residanceLongitude,
                       "email":email] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func deleteMember( memberId: String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/delete-member/" + memberId
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func twilioFetchCallData(callSID: String, completionBlock: @escaping APIClientCompletionHandler) -> Request {
           let serviceName = "twilio/fetch-call-data?sid=" + callSID
           return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
       }
    
    // MARK:- SP Ratings
    
    @discardableResult
    func getSPRatings( spId: String, offset: Int,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "sp/over-all-rating?offset=\(offset)&limit=\(kOffSet)&spProfileId=\(spId)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getUserRatings( offset: Int,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/over-all-rating?offset=\(offset)&limit=\(kOffSet)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getRatings( spId: String, offset: Int,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "sp/over-all-rating?offset=\(offset)&limit=\(kOffSet)&spProfileId=\(spId)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    //user/job/delete/job/5cc2f103a4d48d7ba62c9854
    @discardableResult
    func deleteJob( jobId: String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/delete/job/" + jobId
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func RateSP( review:String, rating:Double, jobId:String, spProfileId:String, gratuity: Double, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/rate-sp"
        let params =  ["review": review, "rating": rating, "jobId":jobId, "spProfileId":spProfileId, "gratuity": gratuity] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getUnratedJob(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "last-unrated-job?userType=user"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Addresses
    
    @discardableResult
    func getRecentAddresses(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/get-address"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func addAddress(address: NewAddress,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/add-address"
        let params =  ["addressType": address.type,"primaryAddress": address.primaryAddress, "streetAddressLine1": address.streetAddressLine1, "state": address.state, "city": address.city, "country": address.country, "latitude": address.latitude, "longitude": address.longitude] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func changePassword(password: String, newPassword: String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/change-password"
        let params =  ["password": password,"newPassword": newPassword] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Job Flow
    
    @discardableResult
    func getAllServices(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "services?latitude=\(CreateJob.shared().latitude)&longitude=\(CreateJob.shared().longitude)"
        //let serviceName = "services/\(CreateJob.shared().latitude)/\(CreateJob.shared().longitude)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getServiceTypes(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-service-types"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getAllSubServices(serviceId : String ,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "sub/services/\(serviceId)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getSPList(offset: Int, type: Int, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/fetch-sp-list?limit=\(kOffSet)&offset=0&type=\(type)"
        let params = ["cleaningFacilityType": CreateJob.shared().facilityTypeId,  "cleaningFacilityValue": CreateJob.shared().facilitySqFtId,"cleaningMode": UserDefaults.standard.integer(forKey: "CleanerRequestType"),"cleaningTier": UserDefaults.standard.string(forKey: "TiersId") ?? "","subServiceId": CreateJob.shared().subServiceId, "latitude": CreateJob.shared().latitude, "longitude": CreateJob.shared().longitude, "jobStartTime": CreateJob.shared().jobStartTime, "companyId": CreateJob.shared().merchantId,"provideServiceInPremises":CreateJob.shared().atSpLocation,"provideServiceInUserPremises": CreateJob.shared().atUserLocation, "weekDay":CreateJob.shared().weekDay,"timeZone": CreateJob.shared().timeZone,"isFilterApplied": CreateJob.shared().isFilterApplied, "minRating": CreateJob.shared().minRating, "maxRating": CreateJob.shared().maxRating, "distance": CreateJob.shared().distance, "gender":CreateJob.shared().barberGender] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getSPProfile( UserProfileId:String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "fetch-sp-profile/\(UserProfileId)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getEstimatedCostBreakdown(promocode: String = "", spProfileId: String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/estimate-breakdown"
        
        if promocode.isEmpty {
            let params = ["subServiceId": CreateJob.shared().subServiceId, "spProfileId": spProfileId, "latitude": CreateJob.shared().latitude,"longitude":CreateJob.shared().longitude] as [String: AnyObject]
            return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)

        } else {
        
            let params = ["subServiceId": CreateJob.shared().subServiceId, "promoCode": promocode, "spProfileId": spProfileId, "latitude": CreateJob.shared().latitude,"longitude":CreateJob.shared().longitude] as [String: AnyObject]
            return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
        }
    }
    
    @discardableResult
    func deleteAccount( _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "delete-account"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
        
    @discardableResult
    func postJob(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/post-job"
        var params:[String:AnyObject] = [:]
        if CreateJob.shared().atUserLocation == true {
            
            if CreateJob.shared().memberId == "" {
                params = ["subServiceId": CreateJob.shared().subServiceId,"subServiceTypeId": CreateJob.shared().subServiceTypeId, "subServiceTypeRate": CreateJob.shared().subServiceTypeRate, "jobStartTime": CreateJob.shared().jobStartTime, "latitude": CreateJob.shared().latitude,"longitude":CreateJob.shared().longitude,"spProfileId":CreateJob.shared().worker.id,"specialInstruction":CreateJob.shared().specialInstruction,"primaryAddress":CreateJob.shared().primaryAddress,"streetAddressLine1":CreateJob.shared().streetAddressLine1,"streetAddressLine2":CreateJob.shared().streetAddressLine2,"city":CreateJob.shared().city,"state":CreateJob.shared().state,"country":CreateJob.shared().country,"workDescription":CreateJob.shared().descriptionText, "promoCode": UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", "jobId": CreateJob.shared().jobId,"provideServiceInPremises":CreateJob.shared().atSpLocation,"provideServiceInUserPremises":CreateJob.shared().atUserLocation,
                "stylePreferenceImage":CreateJob.shared().stylePreferenceImage, "isJobOfferedFor": CreateJob.shared().isJobOfferedFor, "serviceFor": CreateJob.shared().serviceFor, "barberGender": CreateJob.shared().barberGender,"bookingType": CreateJob.shared().bookingType] as [String: AnyObject]
            } else {
                params = ["subServiceId": CreateJob.shared().subServiceId,"subServiceTypeId": CreateJob.shared().subServiceTypeId, "subServiceTypeRate": CreateJob.shared().subServiceTypeRate, "jobStartTime": CreateJob.shared().jobStartTime, "latitude": CreateJob.shared().latitude,"longitude":CreateJob.shared().longitude,"spProfileId":CreateJob.shared().worker.id,"specialInstruction":CreateJob.shared().specialInstruction,"primaryAddress":CreateJob.shared().primaryAddress,"streetAddressLine1":CreateJob.shared().streetAddressLine1,"streetAddressLine2":CreateJob.shared().streetAddressLine2,"city":CreateJob.shared().city,"state":CreateJob.shared().state,"country":CreateJob.shared().country,"workDescription":CreateJob.shared().descriptionText, "promoCode": UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", "jobId": CreateJob.shared().jobId,"provideServiceInPremises":CreateJob.shared().atSpLocation,"provideServiceInUserPremises":CreateJob.shared().atUserLocation,
                "stylePreferenceImage":CreateJob.shared().stylePreferenceImage, "isJobOfferedFor": CreateJob.shared().isJobOfferedFor, "serviceFor": CreateJob.shared().serviceFor, "memberId": CreateJob.shared().memberId, "barberGender": CreateJob.shared().barberGender,"bookingType": CreateJob.shared().bookingType] as [String: AnyObject]
            }
            
            
        } else {
            
            if CreateJob.shared().memberId == "" {
                params = ["subServiceId": CreateJob.shared().subServiceId, "subServiceTypeId": CreateJob.shared().subServiceTypeId, "subServiceTypeRate": CreateJob.shared().subServiceTypeRate, "jobStartTime": CreateJob.shared().jobStartTime, "latitude": CreateJob.shared().selectedSp.permanentAddressLat,"longitude":CreateJob.shared().selectedSp.permanentAddressLong,"spProfileId":CreateJob.shared().worker.id,"specialInstruction":CreateJob.shared().specialInstruction,"primaryAddress":CreateJob.shared().selectedSp.spPrimaryAddress,"streetAddressLine1":CreateJob.shared().streetAddressLine1,"streetAddressLine2":"","city":CreateJob.shared().selectedSp.spCity,"state":CreateJob.shared().selectedSp.spState,"country":CreateJob.shared().selectedSp.spCountry,"workDescription":CreateJob.shared().descriptionText, "promoCode": UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", "jobId": CreateJob.shared().jobId,"provideServiceInPremises":CreateJob.shared().atSpLocation,"provideServiceInUserPremises":CreateJob.shared().atUserLocation, "isJobOfferedFor": CreateJob.shared().isJobOfferedFor, "serviceFor": CreateJob.shared().serviceFor, "barberGender": CreateJob.shared().barberGender,"bookingType": CreateJob.shared().bookingType] as [String: AnyObject]
            } else {
                params = ["subServiceId": CreateJob.shared().subServiceId,"subServiceTypeId": CreateJob.shared().subServiceTypeId, "subServiceTypeRate": CreateJob.shared().subServiceTypeRate, "jobStartTime": CreateJob.shared().jobStartTime, "latitude": CreateJob.shared().selectedSp.permanentAddressLat,"longitude":CreateJob.shared().selectedSp.permanentAddressLong,"spProfileId":CreateJob.shared().worker.id,"specialInstruction":CreateJob.shared().specialInstruction,"primaryAddress":CreateJob.shared().selectedSp.spPrimaryAddress,"streetAddressLine1":CreateJob.shared().streetAddressLine1,"streetAddressLine2":"","city":CreateJob.shared().selectedSp.spCity,"state":CreateJob.shared().selectedSp.spState,"country":CreateJob.shared().selectedSp.spCountry,"workDescription":CreateJob.shared().descriptionText, "promoCode": UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", "jobId": CreateJob.shared().jobId,"provideServiceInPremises":CreateJob.shared().atSpLocation,"provideServiceInUserPremises":CreateJob.shared().atUserLocation, "isJobOfferedFor": CreateJob.shared().isJobOfferedFor, "serviceFor": CreateJob.shared().serviceFor, "memberId": CreateJob.shared().memberId, "barberGender": CreateJob.shared().barberGender,"bookingType": CreateJob.shared().bookingType] as [String: AnyObject]
            }
            
        }
        
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    //user/fetch-contact-info
    @discardableResult
    func getContactInfo(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-contact-info"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK: - Payment
    
    @discardableResult
    func fetchClientSecret(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
    let serviceName = "stripe/user/setup/customer"
    return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getStripeCustomer(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "stripe/customer"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func addCard(token: String, isFromApplePay: Bool, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "stripe/card/add"
        
        let param = ["paymentMethodID": token,
                     "isFromApplePay": isFromApplePay
            ] as [String: AnyObject]
        return sendRequest(serviceName, parameters: param, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func changeDefaulrCard(cardId: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "stripe/card/default"
        let param = ["cardId": cardId] as [String: AnyObject]
        return sendRequest(serviceName, parameters: param, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func deleteCard(cardId: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "stripe/card/delete"
        let param = ["cardId": cardId] as [String: AnyObject]
        return sendRequest(serviceName, parameters: param, httpMethod: .delete, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Share
    
    @discardableResult
    func getReferralCode(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/getReferralInfo"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func updateUseCreditfirst(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/useReferralCreditStatus"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK: - Job History
    
    @discardableResult
    func getJobs( listType:Int, offset:Int,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/listing?listType=\(listType)&offset=\(offset)&limit=\(kOffSet)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getJobDetail( jobId:String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/\(jobId)/detail"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK: - Notifications
    
    @discardableResult
    func fetchNotifications(offset:Int, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user-notification?limit=\(kOffSet)&offset=\(offset)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func actionOnNotification(WithType type: Int, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "action-notifications"
        let params = ["type": type, "userType": "user"] as [String: AnyObject]
        
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }

    //
    @discardableResult
    func checkRegion(WithType lat: Double,long:Double, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/check/allowed/locations"
        let params = ["lat": lat, "long": long] as [String: AnyObject]
        
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Cancel Job
    
    @discardableResult
    func cancellationJobConfirmation(jobId: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/confirm/cancellation"
        let params = ["jobId": jobId] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func fetchCancellationReason(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "cancellation-reasons?userType=1"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func cancelJob(withJobId jobId: String,reasonId: String, other: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/job/cancel"
        let params = reasonId == "" ? ["jobId":jobId ,"reasonText": other] as [String: AnyObject] : ["jobId": jobId ,"reasonId": reasonId,"reasonText": other] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Version Update
    
    @discardableResult
    func checkVersion( _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "check-version"
        let nsObject: AnyObject? = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as AnyObject
        let version: String = nsObject as? String ?? "1.0.0"
        let versionNumber = Int(version.replacingOccurrences(of: ".", with: ""))!
        let params = ["versionCode": versionNumber, "deviceType": "ios", "userType":"user"] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK:- Terms & Condition Update
    
    @discardableResult
    func checkTermsConditionUpdate(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "current/privacy-termConditions?userType=user"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getTermsConditionUpdate(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "privacy-term-conditions?userType=user"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getTiers(type:Int, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "sp/get-tiers?type=\(type)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    
    @discardableResult
    func updateTermsCondition( isTermAndConditionUpdate: Bool, isPrivacyPolicyUpdate:Bool, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "update/privacy-termConditions?userType=user"

        let params = ["isTermAndConditionUpdate": true, "isPrivacyPolicyUpdate": true] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .put, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK: - Chat
    
    @discardableResult
    func getPreviousChat(withPackageId packageId: String, offset: Int,spId: Int,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "chatting/thread/\(packageId)?offset=\(offset)&limit=\(kOffSet)&userType=1"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    // MARK: - facilities
    @discardableResult
    func updateFacilities(withTools facilities: [String], _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/facilities"
        let params =  ["facilities": facilities] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func fetchFacilities(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        
        let serviceName = "user/facilities"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    
    // MARK: - Google Map Api
    
//    func getdistanceFromGoogleMap(_ completionBlock: @escaping APIClientCompletionHandler) {
//        
//        //https://maps.googleapis.com/maps/api/directions/json?origin=Boston,MA&destination=Concord,MA&waypoints=via:Charlestown,MA|via:Lexington,MA&departure_time=now&key=YOUR_API_KEY
//        //&mode=driving&sensor=false&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4
//        var mode = "&mode=driving&sensor=false&alternatives=true&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4"
//        
//        if Package.shared.dropOffLocations.count > 1 {
//            mode = "&mode=driving&sensor=false&waypoints="
//            
//            for index in 0..<Package.shared.dropOffLocations.count - 1 {
//                //via:
//                mode.append("via:\(Package.shared.dropOffLocations[index].lat),\(Package.shared.dropOffLocations[index].long)|")
//            }
//            
//            mode.removeLast()
//            mode.append("&alternatives=true&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4")
//        }
//        
//        let url = "https://maps.googleapis.com/maps/api/directions/json?origin=\(Package.shared.pickupLocation.lat),\(Package.shared.pickupLocation.long)&destination=\((Package.shared.dropOffLocations.last?.lat)!),\((Package.shared.dropOffLocations.last?.long)!)\(mode)"
//        
//        Alamofire.request(url.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!, method: .get).responseJSON { response in
//            let result = response.result
//            switch result {
//            case .success:
//                
//                if let responseData : Data = response.data {
////                    if response.error != nil {
//                    //let responseString = String(data: responseData, encoding: String.Encoding.utf8)
//                        //print("\n=========   Response Body   ========== \n" + responseString!)
////                    } else {
////                        completionBlock(nil,  response.error! as NSError)
////                    }
//                    
//                } else {
//                    print("\n=========   Response Body   ========== \n" + "Found Response Body Nil")
//                }
//                
//                completionBlock(response.result.value as AnyObject?, nil)
//                
//            case .failure(let error):
//                completionBlock(nil, error as NSError)
//            }
//        }
//    }
    
//    func getdistanceFromGoogleMapForDetail(locations:[PackageLocation],_ completionBlock: @escaping APIClientCompletionHandler) {
//
//        //https://maps.googleapis.com/maps/api/directions/json?origin=Boston,MA&destination=Concord,MA&waypoints=via:Charlestown,MA|via:Lexington,MA&departure_time=now&key=YOUR_API_KEY
//        //&mode=driving&sensor=false&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4
//        var mode = "&mode=driving&sensor=false&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4"
//
//        if locations.count > 2 {
//            mode = "&mode=driving&sensor=false&waypoints="
//
//            for index in 1..<locations.count - 1 {
//                //via:
//                mode.append("via:\(locations[index].latitude),\(locations[index].longitude)|")
//            }
//
//            mode.removeLast()
//            mode.append("&alternatives=true&key=AIzaSyABcI6ggua7atkJtSbIUAG6dCpZbYnQ3A4")
//        }
//
//        let url = "https://maps.googleapis.com/maps/api/directions/json?origin=\(locations[0].latitude),\(locations[0].longitude)&destination=\((locations.last?.latitude)!),\((locations.last?.longitude)!)\(mode)"
//
//        Alamofire.request(url.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!, method: .get).responseJSON { response in
//            let result = response.result
//            switch result {
//            case .success:
//
//                if let responseData : Data = response.data {
//                    //                    if response.error != nil {
//                    //let responseString = String(data: responseData, encoding: String.Encoding.utf8)
//                    //print("\n=========   Response Body   ========== \n" + responseString!)
//                    //                    } else {
//                    //                        completionBlock(nil,  response.error! as NSError)
//                    //                    }
//
//                } else {
//                    print("\n=========   Response Body   ========== \n" + "Found Response Body Nil")
//                }
//
//                completionBlock(response.result.value as AnyObject?, nil)
//
//            case .failure(let error):
//                completionBlock(nil, error as NSError)
//            }
//        }
//    }
    
    // MARK: - Image Uploading

    func uploadImage(image: UIImage, type: UploadImageType, _ completionBlock: @escaping (_ success: Bool, _ imageUrl: String) -> Void ) {

        let rotatedImage = image.rotateImage()
        var imageUrl = ""

        if type == UploadImageType.identityDocumentsImages {
            imageUrl = "driver/upload/identity/documents"

        } else if type == UploadImageType.GeneralImages {
            imageUrl = "upload/general/image"

        } else if type == UploadImageType.profileImage {
            imageUrl = "upload/profile-image"
        } else if type == UploadImageType.preferenceImages {
            imageUrl = "upload/style-preference"
        } else {
            imageUrl = "upload/image"
        }

        Alamofire.upload(multipartFormData: { (multipartFormData) in
            multipartFormData.append(rotatedImage.jpeg(.lowest)!, withName: "image", fileName: "file.jpeg", mimeType: "image/jpeg")

        }, to: URL(string: "\(kBaseUrl)\(imageUrl)")!) { (result) in

            switch result {
            case .success(let upload, _, _):

                upload.uploadProgress(closure: { (progress) in
                    print(progress)
                })

                upload.responseJSON { response in

                    if let json = response.result.value as? [String:Any] {

                        if let data = Mapper<SignIn>().map(JSONObject: json) {
                            print(data.imageUrl)
                            completionBlock(true, data.imageUrl)
                        }

                    } else {
                        completionBlock(false, "")
                    }
                }

            case .failure( _):
                completionBlock(false, "")
                //print encodingError.description
            }
        }
    }
    
    
    // MARK: - Promo Code
    
    @discardableResult
    func getPromocodes(withOffset offset: Int, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-promo-code"
        let params = ["offset": offset, "limit": kOffSet] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func applyPromocode(withPromoCodeId promoCodeId: Int, promoCode: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/promoCode/apply"
        
        var params = ["promoCode": promoCode] as [String: AnyObject]
        
        if promoCode == "" {
            params = ["promoCodeId": promoCodeId] as [String: AnyObject]
        }
        
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getLastUsedPromocode( _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/promoCode"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
    @discardableResult
    func getFiltersData(selectedModeId: String, _ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/discovery/filters?interestTypeId=\(selectedModeId)"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
       }
    
    @discardableResult
    func sendMessageToContactSupporter(message: String,_ completionBlock: @escaping APIClientCompletionHandler) -> Request {

        let serviceName = "contactSupportMessage"
        let params =  ["message": message] as [String: AnyObject]
        return sendRequest(serviceName, parameters: params, httpMethod: .post, headers: nil, completionBlock: completionBlock)
    }
    
    @discardableResult
    func getUserWallet(_ completionBlock: @escaping APIClientCompletionHandler) -> Request {
        let serviceName = "user/fetch-wallet"
        return sendRequest(serviceName, parameters: nil, httpMethod: .get, headers: nil, completionBlock: completionBlock)
    }
}
