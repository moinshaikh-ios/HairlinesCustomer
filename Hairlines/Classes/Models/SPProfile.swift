//
//  SPProfile.swift
//  TradesMen
//
//  Created by Umer mac on 07/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper


typealias SPProfileCompletionHandler = (_ result: SPProfile, _ error: NSError?) -> Void

class SPProfile: Mappable {
    var id  = ""
    var about = ""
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
    var languages = [SelectedLanguage]()
    var services = [Service]()
    var jobCount = 0
    var tools = [String]()
    var referenceImages = [String]()
    var gender = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id               <- map["_id"]
        name             <- map["name"]
        about            <- map["about"]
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
        languages        <- map["languages"]
        services         <- map["services"]
        jobCount         <- map["jobsDone"]
        tools            <- map["tools"]
        referenceImages  <- map["referenceImages"]
        gender              <- map["gender"]
    }
    
    func getSPProfile(userId: String ,viewController: UIViewController ,completionBlock: @escaping SPProfileCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getSPProfile(UserProfileId: userId) { (result, error) in
            
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                if let data = Mapper<SPProfile>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class SelectedLanguage: Mappable {
    
    var languageName = ""
    var proficiencyLevel = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        languageName        <- map["label"]
        proficiencyLevel    <- map["proficiency"]
    }
}
