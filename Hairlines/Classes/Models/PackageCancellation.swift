//
//  PackageCancellation.swift
//  Boon4
//
//  Created by Umer mac on 29/10/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import Foundation
import ObjectMapper

typealias PackageCancellationCompletionHandler = (_ result: Reasons, _ error: NSError?) -> Void

class Reasons: Mappable {
    
    var reasons = [Reason]()
    var message = ""
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        reasons             <- map["reasonList"]
        message             <- map["message"]
    }
    
    func cancellationJobConfirmation(jobId: String, viewController: UIViewController, completionBlock: @escaping PackageCancellationCompletionHandler) {
        completionBlock(self, nil)
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.cancellationJobConfirmation(jobId: jobId) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Reasons>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
    
    func loadData(packageId: String, viewController: UIViewController, completionBlock: @escaping PackageCancellationCompletionHandler) {
        completionBlock(self, nil)
        Utility.showLoading(viewController: viewController)

        APIClient.shared.fetchCancellationReason() { (result, error) in

            Utility.hideLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {

                if let data = Mapper<Reasons>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
    
    func cancelPackage(packageId: String,reasonId: String, other: String, viewController: UIViewController, completionBlock: @escaping PackageCancellationCompletionHandler) {
        completionBlock(self, nil)
        Utility.showLoading(viewController: viewController)

        APIClient.shared.cancelJob(withJobId: packageId, reasonId: reasonId, other: other) { (result, error) in

            Utility.hideLoading(viewController: viewController)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)

            } else {
                completionBlock(self, nil)
            }
        }
    }
  
}

class Reason: Mappable {
    
    var id = ""
    var reason = ""
    var descriptionText = ""
    var isSelected = false
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        id      <- map["_id"]
        reason  <- map["reason"]
    }
}
