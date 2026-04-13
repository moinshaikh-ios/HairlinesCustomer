//
//  StripeCustomer.swift
//  Help Connect
//
//  Created by Umair Afzal on 27/12/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import Foundation
import ObjectMapper

import Foundation
import ObjectMapper

typealias StripeCustomerCompletionHandler = (_ result: StripeCustomer, _ error: NSError?) -> Void

class StripeCustomer: Mappable {

    var id = ""
    var createdAt = ""
    var updatedAt = ""
    var customerId = ""
    var userId = ""
    var defaultSource = ""
    var cards = [CreditCards]()

    required init?(map: Map) {

    }

    func mapping(map: Map) {
        id                      <- map["customer._id"]
        createdAt               <- map["customer.createdAt"]
        updatedAt               <- map["customer.updatedAt"]
        customerId              <- map["customer.customerId"]
        userId                  <- map["customer.userId"]
        defaultSource           <- map["customer.default_source"]
        cards                   <- map["cards"]

        postMapping()
    }


    func postMapping() {

        for card in cards {

            if defaultSource == card.cardId {
                card.isDefaultCard = true
            }
        }
    }
}

class CreditCards: Mappable {

    var cardId = ""
    private var brand = ""
    var expMonth : Int = 0
    var expYear : Int = 2000
    var lastFour : Int = 0000
    var id  = ""
    var isDefaultCard = false

    var image: UIImage {
        if brand.lowercased().contains("visa") {
            return #imageLiteral(resourceName: "icon_paymentmethod_visa")
        } else if brand.lowercased().contains("mastercard") {
             return #imageLiteral(resourceName: "icon_paymentmethod_mastercard")
        } else if brand.lowercased().contains("apple") {
            return #imageLiteral(resourceName: "icon_paymentmethod_applepay")
        } else if brand.lowercased().contains("unionpay") {
            return #imageLiteral(resourceName: "icon_payment")
        } else {
             return #imageLiteral(resourceName: "icon_payment")
        }
    }
    
    var brandNameToShow: String {
        if brand.lowercased().contains("visa") {
                  return "Visa"
              } else if brand.lowercased().contains("mastercard") {
                   return "MasterCard"
              } else if brand.lowercased().contains("apple") {
                  return "Apple Pay"
              } else if brand.lowercased().contains("unionpay") {
                  return "UnionPay"
              } else if brand.lowercased().contains("google") {
                  return "Google Pay"
              } else {
                   return brand
              }
    }
    
    required init?(map: Map) {

    }

    func mapping(map: Map) {
        cardId                  <- map["cardId"]
        brand                   <- map["brand"]
        expMonth                <- map["expMonth"]
        expYear                 <- map["expYear"]
        lastFour                <- map["lastFour"]
        id                      <- map["_id"]
        isDefaultCard           <- map["isDefault"]
    }

}


extension StripeCustomer {
    
    func getStripeCustomer(viewController: UIViewController, completionBlock: @escaping StripeCustomerCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getStripeCustomer { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<StripeCustomer>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        }
    }
    
    
    func changeDefaulrCard(cardId: String, viewController: UIViewController,completionBlock: @escaping StripeCustomerCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.changeDefaulrCard(cardId: cardId) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<StripeCustomer>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        }
    }
    
    func deleteCard(cardId: String, viewController: UIViewController,completionBlock: @escaping StripeCustomerCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.deleteCard(cardId: cardId) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<StripeCustomer>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        }
    }
    
    func addCard(token: String, isFromApplePay: Bool, viewController: UIViewController,completionBlock: @escaping StripeCustomerCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.addCard(token: token, isFromApplePay: isFromApplePay ) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<StripeCustomer>().map(JSONObject: result) {
                    completionBlock(data, error)
                }
            }
        }
    }
}
