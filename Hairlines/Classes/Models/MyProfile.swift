//
//  MyProfile.swift
//  TradesMen Worker
//
//  Created by Umer mac on 07/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

typealias ProfileCompletionHandler = (_ result: MyProfile, _ error: NSError?) -> Void
typealias SPRatingsCompletionHandler = (_ result: Ratings, _ error: NSError?) -> Void
typealias ShareCompletionBlock = (_ result: Share, _ error: NSError?) -> Void

class MyProfile: Mappable {
    var id  = ""
    var userAccountId = ""
    var name = ""
    var firstName = ""
    var lastName = ""
    var phonePreFix = ""
    var phoneNumber = ""
    var email = ""
    var profileImage = ""
    var avgRating: Float = 0.0
    var ratingAndReview = [Rating]()
    var currency = ""
    var companyName = ""
    
    var gender = ""
    var dateOfBirth: Double = 0.0
    var isPhysicallyDisabled = 0
    var residanceName = ""
    var instituteName = ""
    var residanceAddress = Mapper<NewAddress>().map(JSONObject: [:])!
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id               <- map["_id"]
        userAccountId    <- map["userAccountId"]
        name             <- map["name"]
        firstName        <- map["firstName"]
        lastName         <- map["lastName"]
        phonePreFix      <- map["phonePreFix"]
        phoneNumber      <- map["phoneNumber"]
        email            <- map["email"]
        profileImage     <- map["profileImage"]
        avgRating        <- map["avgRating"]
        ratingAndReview  <- map["ratingAndReview"]
        currency         <- map["currency"]
        companyName      <- map["companyName"]
        name = firstName + lastName
        
        gender          <- map["gender"]
        dateOfBirth     <- map["dateOfBirth"]
        isPhysicallyDisabled <- map["isPhysicallyDisabled"]
        residanceName       <- map["residanceName"]
        residanceAddress    <- map["residanceAddress"]
        instituteName       <- map["instituteName"]
        
        
    }
    
    func getUserProfile(viewController: UIViewController, completionBlock: @escaping ProfileCompletionHandler) {
        completionBlock(self, nil)
        Utility.showLoading(viewController: viewController)

        APIClient.shared.getUserProfile { (result, error) in

            Utility.hideLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {
                if let data = Mapper<MyProfile>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class Ratings: Mappable {
    var ratings = [Rating]()
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        ratings     <- map["overAllRating"]
    }
    
    func getUserRatings(offset:Int ,viewController: UIViewController ,completionBlock: @escaping SPRatingsCompletionHandler) {
        completionBlock(self, nil)
        Utility.showListLoading(viewController: viewController)

        APIClient.shared.getUserRatings(offset: offset) { (result, error) in

            Utility.hideListLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {
                if let data = Mapper<Ratings>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }

    
    func getRatings(spId: String, offset:Int ,viewController: UIViewController ,completionBlock: @escaping SPRatingsCompletionHandler) {
        completionBlock(self, nil)
        Utility.showListLoading(viewController: viewController)

        APIClient.shared.getRatings(spId: spId,offset: offset) { (result, error) in

            Utility.hideListLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {
                if let data = Mapper<Ratings>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }

    
    func getSPRatings(spId: String, offset:Int ,viewController: UIViewController ,completionBlock: @escaping SPRatingsCompletionHandler) {
        completionBlock(self, nil)
        Utility.showListLoading(viewController: viewController)
        
        APIClient.shared.getSPRatings(spId: spId, offset: offset) { (result, error) in
            
            Utility.hideListLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                if let data = Mapper<Ratings>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
    
}

class Rating: Mappable {
    var id = ""
    var rating: Double = 0.0
    var review = ""
    var name = ""
    var profileImage = ""
    var avgRating : Float = 0.0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id           <- map["_id"]
        rating       <- map["rating"]
        review       <- map["review"]
        name         <- map["name"]
        profileImage <- map["profileImage"]
        avgRating    <- map["avgRating"]
    }
}

class Share: Mappable {
    
    var refferCode = ""
    var referralEarning = 0.0
    var useCreditFirst = true
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        refferCode                         <- map["referralCode"]
        referralEarning                    <- map["referralEarnings"]
        useCreditFirst                     <- map["useReferralAmount"]
    }
    
    func getReferralCode(viewController: UIViewController, completionBlock: @escaping ShareCompletionBlock) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getReferralCode({ (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Share>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        })
    }
    
    func updateUseCreditfirst(viewController: UIViewController, completionBlock: @escaping ShareCompletionBlock) {
        
        APIClient.shared.updateUseCreditfirst() { (result, error) in
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Share>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        }
    }
}

class BadgeCount: Mappable {
    var notificationCount = 0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        notificationCount    <- map["notificationCount"]
    }
    
    func getBadgeCount(completionBlock: @escaping (_ result: BadgeCount, _ error: NSError?) -> Void) {
        
        APIClient.shared.getBadgeCount { (result, error) in
            
            if error == nil {
                if let data = Mapper<BadgeCount>().map(JSONObject: result) {
                    User.shared.notificationBadge = data.notificationCount
                    completionBlock(data, nil)
                }
                
            } else {
                completionBlock(self, error)
            }
        }
    }
    
}
