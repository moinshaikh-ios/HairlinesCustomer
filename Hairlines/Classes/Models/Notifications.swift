//
//  Notifications.swift
//  Boon4
//
//  Created by Umer mac on 03/11/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import Foundation
import ObjectMapper

typealias NotificationsCompletionHandler = (_ result: Notifications, _ error: NSError?) -> Void
typealias UnRatedJobCompletionHandler = (_ result: UnRatedJob, _ error: NSError?) -> Void

class Notifications: Mappable {
    
    var formattedNotifications = [NotificationModel]()
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        formattedNotifications      <- map["notificationData"]
    }
    
    func loadData(viewController: UIViewController, offset:Int, completionBlock: @escaping NotificationsCompletionHandler) {
        Utility.showListLoading(viewController: viewController)
        
        APIClient.shared.fetchNotifications(offset: offset) { (result, error) in
            
            Utility.hideListLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Notifications>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
    
    func actionOnNotification(viewController: UIViewController, type: Int, completionBlock: @escaping NotificationsCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        APIClient.shared.actionOnNotification(WithType: type) { (result, error) in
            Utility.hideLoading(viewController: viewController)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: viewController)
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<Notifications>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}

class NotificationModel: Mappable {
    
    var notificationId = ""
    var notificationType = 0
    var jobId = ""
    var isRead = false
    var name = ""
    var message = ""
    var timePassed = ""
    var image = ""
    var shouldNavigate = true
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        notificationId      <- map["_id"]
        notificationType    <- map["notificationType"]
        jobId               <- map["jobId"]
        isRead              <- map["isRead"]
        name                <- map["name"]
        message             <- map["message"]
        timePassed          <- map["timeAgo"]
        image               <- map["profileImage"]
        shouldNavigate      <- map["shouldNavigate"]
        postMapping()
    }
    
    func postMapping() {
        message = "<html><body><span style=\"font-family:'Ubuntu'; font-size: 12pt;\">" + message + "</span></body></html>"
    }
}

class UnRatedJob: Mappable {
    
    var jobId = ""
    var spProfileId = ""
    var name = ""
    var avgRating: Float = 0.0
    var profileImage = ""
    var gratuities = [Int]()
    var isUnratedJobExist = false
    
    required init?(map: Map) {
        
    }
    
    func mapping(map: Map) {
        jobId           <- map["jobId"]
        spProfileId     <- map["spProfileId"]
        name            <- map["name"]
        avgRating       <- map["avgRating"]
        profileImage    <- map["profileImage"]
        gratuities      <- map["gratuity"]
        isUnratedJobExist    <- map["isUnratedJobExist"]
    }
    
    
    func fetchUnRatedJob(viewController: UIViewController, completionBlock: @escaping UnRatedJobCompletionHandler) {
        
        APIClient.shared.getUnratedJob() { (result, error) in
            
            if error != nil {
                completionBlock(self, error)
                
            } else {
                
                if let data = Mapper<UnRatedJob>().map(JSONObject: result) {
                    completionBlock(data, nil)
                }
            }
        }
    }
}
