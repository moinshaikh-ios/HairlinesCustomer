//
//  Filter.swift
//  Gossyp
//
//  Created by Junaid ios on 18/03/2020.
//  Copyright © 2020 Junaid ios. All rights reserved.
//

import Foundation
import ObjectMapper


typealias FilterCompletionHandler = (_ result: Filter, _ error: NSError?) -> Void

class Filter: Mappable {
    
    //var questions = [WeMetList]()
    ///var genders:[GossypGenders] = []
    var age = Mapper<Age>().map(JSON: [:])!
    var distance = Mapper<Distance>().map(JSON: [:])!
    var communities:[Communities] = []
    ///var interestTypes:[InterestType] = []
    var avatarImage = ""
    var isAccountVerified = false
    var isOnline = false
    var isOnlineBeforeDNDStart = false
    var isMarketEnabled = false
    var rewardPoints = 0
    var selectedCommunities = [String]()
    var selectedGenders = [String]()
    var profileLevelType = 0
    var profileLevel = ""
    
    required init?(map: Map) {
        
    }

    func mapping(map: Map) {
        ///genders                 <- map["genders"]
        age                     <- map["age"]
        distance                <- map["distance"]
        communities             <- map["communities"]
        ///interestTypes           <- map["interestTypes"]
        avatarImage             <- map["avatarImage"]
        isAccountVerified       <- map["isAccountVerified"]
        isOnline                <- map["isOnline"]
        rewardPoints            <- map["rewardPoints"]
        selectedCommunities     <- map["selectedCommunities"]
        selectedGenders         <- map["selectedGenders"]
        profileLevelType        <- map["profileLevelType"]
        profileLevel            <- map["profileLevel"]
        isMarketEnabled         <- map["isMarketEnabled"]
        isOnlineBeforeDNDStart  <- map["isOnlineBeforeDNDStart"]
        
//        avatarImage = AWSService().getPreSignedURL(S3DownloadKeyName: avatarImage.replacingOccurrences(of: kS3Prefix, with: ""))
    }
    
    func getFilters(viewController: UIViewController, selectedModeId: String, completionBlock: @escaping FilterCompletionHandler) {
        //// Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getFiltersData(selectedModeId: selectedModeId) { (result, error) in
            
            // // Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Filter>().map(JSONObject: result) {
                    
                    //                    if let dataCopy = Mapper<Filter>().map(JSONObject: result) {
                    //                        User.shared.orignalFilters = dataCopy
                    //                    }
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class Age: Mappable {
    
    var minAge = 0.0
    var maxAge = 5.0
    var isEnabled = false
//    var sliderValue:[CGFloat] = [16.0,40.0]
    var selectedMinAge: Double = 0.0
    var selectedMaxAge: Double = 0.0
    
    required init?(map: Map) {
        
    }

    func mapping(map: Map) {
        minAge          <- map["minAge"]
        maxAge          <- map["maxAge"]
        isEnabled       <- map["isEnabled"]
        selectedMinAge  <- map["selectedMinAge"]
        selectedMaxAge  <- map["selectedMaxAge"]
        
    }
}

class Distance: Mappable {
    
    var minDistance: Float = 0
    var maxDistance: Float = 0
    var isEnabled = false
//    var sliderValue: Float = 0
    var selectedMaxDistance = 0
        // [CGFloat] = [0.0,100.0]
    required init?(map: Map) {
        
    }

    func mapping(map: Map) {
        minDistance          <- map["minDistance"]
        maxDistance          <- map["maxDistance"]
        isEnabled            <- map["isEnabled"]
        selectedMaxDistance  <- map["selectedMaxDistance"]
    }
}

class Communities: Mappable {
    
    var communityId = ""
    var community = ""
    var isSelected = false
    
    required init?(map: Map) {
        
    }

    func mapping(map: Map) {
        communityId          <- map["communityId"]
        community            <- map["community"]
    }
}

/*
class InterestType: Mappable, Encodable, Decodable {
    
    var interestTypeId = ""
    var type = 0
    var name = ""
    var isSelected = false
    var isDatingLookingForOptionRequired = false
    var lookingFor = Mapper<GossypLookingFor>().map(JSON: [:])!
//    var image = UIImage(named: "icon_mode_friendship")
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        interestTypeId                      <- map["interestTypeId"]
        type                                <- map["type"]
        name                                <- map["name"]
        isSelected                          <- map["isSelected"]
        isDatingLookingForOptionRequired    <- map["isDatingLookingForOptionRequired"]
        lookingFor                          <- map["lookingFor"]
//        image = getIcons()
    }
    
    func getIcons() -> UIImage? {
        return type == 2 ? UIImage(named: "icon_mode_love") : UIImage(named: "icon_mode_friendship")
    }
}
*/
