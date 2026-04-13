//
//  PromoCode.swift
//  My Groser
//
//  Created by Huzaifa on 08/05/2019.
//  Copyright © 2019 MobInspire. All rights reserved.
//

import Foundation
import ObjectMapper

typealias PromoCodesCompletionHandler = (_ result: PromoCodes, _ error: NSError?, _ message: String?) -> Void

class PromoCodes: Mappable {
    
    var promoCodes = [PromoCode]()
    var totalCount: Int = 0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        promoCodes                    <- map["fetchPromoCodes"]
        totalCount                    <- map["totalCount"]
    }
    
    func getPromoCodes(viewController: UIViewController, offset: Int, showLoading: Bool = true, completionBlock: @escaping PromoCodesCompletionHandler) {
        
//        if showLoading {
//            Utility.showLoading(viewController: viewController)
//        }
        // ,, message
        APIClient.shared.getPromocodes(withOffset: offset) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error, "")
                
            } else {
                
                if let data = Mapper<PromoCodes>().map(JSONObject: result) {
                    completionBlock(data, nil, "")
                }
            }
        }
    }
    
    
}

class LastPromoCode: Mappable {
    
    var isPromoApplied = false
    var promoCode = Mapper<PromoCode>().map(JSONObject: [:])!
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        isPromoApplied              <- map["isPromoApplied"]
        promoCode                   <- map["promoCode"]
    }
    
//    func getPromoCodes(viewController: UIViewController, completionBlock: @escaping (_ result: LastPromoCode, _ error: NSError?, _ message: String?) -> Void) {
//        
//        Utility.showLoading(viewController: viewController)
//        
//        APIClient.shared.getLastUsedPromocode { (result, error, message) in
//            Utility.hideLoading(viewController: viewController)
//            
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error, message)
//                
//            } else {
//                
//                if let data = Mapper<LastPromoCode>().map(JSONObject: result) {
//                    completionBlock(data, nil, message)
//                }
//            }
//        }
//    }
    
    func applyPromoCodes(viewController: UIViewController, promocodeId: Int, promoCode: String, completionBlock: @escaping (_ result: LastPromoCode, _ error: NSError?, _ message: String?) -> Void) {
        
        Utility.showLoading(viewController: viewController)
        //, message
        APIClient.shared.applyPromocode(withPromoCodeId: promocodeId, promoCode: promoCode) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                //, topConstraint: 20
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error, "")
                
            } else {
                
                if let data = Mapper<LastPromoCode>().map(JSONObject: result) {
                    completionBlock(data, nil, "")
                }
            }
        }
    }
}

class PromoCode: NSObject, NSCoding, Encodable, Decodable, Mappable {
    var id = ""
    var code = ""
    var startDate: Double = 0.0
    var expiryDate: Double = 0.0
    var percentage: Int = 1
    var maxDiscount: Double = 0
    var promoType: Int = 0
    var name = ""
    var totalCount: Int = 0
    var promoText = ""
    var promoImage = ""
    var isAdded = false
    var canUse = false
    var applicantType: Int = 0
    var isPromoApplied = false
    var isExpired = false
    var promoCodeName = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        id                      <- map["_id"]
        code                    <- map["code"]
        startDate               <- map["startDate"]
        expiryDate              <- map["expiryDate"]
        percentage              <- map["percentage"]
        maxDiscount             <- map["maxDiscount"]
        promoType               <- map["type"]
        name                    <- map["name"]
        promoText               <- map["promoText"]
        promoImage              <- map["image"]
        totalCount              <- map["totalCount"]
        isAdded                 <- map["isAdded"]
        canUse                  <- map["canUse"]
        isExpired               <- map["isExpired"]
        applicantType           <- map["applicantType"]
        promoCodeName           <- map["promoCodeName"]
    }
    
    required init?(coder: NSCoder) {
        
    }
    
    func encode(with coder: NSCoder) {
        
    }
    
    /*
    required init(coder decoder: NSCoder) {
        self.id = decoder.containsValue(forKey: "id") ? decoder.decodeObject(forKey: "id") as? String ?? "" : ""
        self.code = decoder.containsValue(forKey: "code") ? decoder.decodeObject(forKey: "code") as! String : ""
        self.startDate = decoder.containsValue(forKey: "startDate") ? decoder.decodeDouble(forKey: "startDate") : 0.0
        self.expiryDate = decoder.containsValue(forKey: "expiryDate") ? decoder.decodeDouble(forKey: "expiryDate") : 0.0
        self.percentage = decoder.containsValue(forKey: "percentage") ? decoder.decodeInteger(forKey: "percentage") : 0
        self.maxDiscount = decoder.containsValue(forKey: "maxDiscount") ? decoder.decodeDouble(forKey: "maxDiscount") : 0.0
        self.promoType = decoder.containsValue(forKey: "promoType") ? decoder.decodeInteger(forKey: "promoType") : 0
        self.promoText = decoder.containsValue(forKey: "promoText") ? decoder.decodeObject(forKey: "promoText") as! String : ""
        self.promoImage = decoder.containsValue(forKey: "promoImage") ? decoder.decodeObject(forKey: "promoImage") as! String : ""
        self.totalCount = decoder.containsValue(forKey: "totalCount") ? decoder.decodeInteger(forKey: "totalCount") : 0
        self.isAdded = decoder.containsValue(forKey: "isAdded") ? decoder.decodeBool(forKey: "isAdded") : false


  self.isExpired = decoder.containsValue(forKey: "isExpired") ? decoder.decodeBool(forKey: "isExpired") : false
  self.canUse = decoder.containsValue(forKey: "canUse") ? decoder.decodeBool(forKey: "canUse") : false

        self.applicantType = decoder.containsValue(forKey: "applicantType") ? decoder.decodeInteger(forKey: "applicantType") : 0
    }
    
    func encode(with coder: NSCoder) {
        coder.encode(id, forKey: "id")
        coder.encode(code, forKey: "code")
        coder.encode(startDate, forKey: "startDate")
        coder.encode(expiryDate, forKey: "expiryDate")
        coder.encode(percentage, forKey: "percentage")
        coder.encode(maxDiscount, forKey: "maxDiscount")
        coder.encode(promoType, forKey: "promoType")
        coder.encode(promoText, forKey: "promoText")
        coder.encode(promoImage, forKey: "promoImage")
        coder.encode(totalCount, forKey: "totalCount")
        coder.encode(isAdded, forKey: "isAdded")
        coder.encode(isExpired, forKey: "isExpired")
        coder.encode(canUse, forKey: "canUse")
        coder.encode(applicantType, forKey: "applicantType")
    }
    */
}
