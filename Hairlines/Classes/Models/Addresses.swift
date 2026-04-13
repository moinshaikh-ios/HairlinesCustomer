//
//  Addresses.swift
//  TradesMen
//
//  Created by Umer mac on 28/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import ObjectMapper

typealias AddressCompletionHandler = (_ result: AddressList, _ error: NSError?) -> Void
typealias NewaddressCompletionHandler = (_ result: NewAddress, _ error: NSError?) -> Void


class AddressList: Mappable {
    var addresses = [NewAddress]()
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        addresses  <- map["address"]
    }
    
    func loadData(viewController: UIViewController, completionBlock: @escaping AddressCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.getRecentAddresses() { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<AddressList>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class NewAddress: Mappable {
    var type = 0
    var latitude = 0.0
    var longitude = 0.0
    var primaryAddress = ""
    var streetAddressLine1 = ""
    var streetAddressLine2 = ""
    var city = ""
    var state = ""
    var country = ""
    
    
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        type                <- map["type"]
        latitude            <- map["latitude"]
        longitude           <- map["longitude"]
        primaryAddress      <- map["primaryAddress"]
        streetAddressLine1  <- map["streetAddressLine1"]
        streetAddressLine2  <- map["streetAddressLine2"]
        city                <- map["city"]
        state               <- map["state"]
        country             <- map["country"]
    }
    
    
    func addAddress(viewController: UIViewController, address: NewAddress,completionBlock: @escaping NewaddressCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.addAddress( address: address) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                completionBlock(self, nil)
//                if let data = Mapper<NewAddress>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
            }
        }
    }
}
