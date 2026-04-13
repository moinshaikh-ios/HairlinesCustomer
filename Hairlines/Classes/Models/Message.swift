//
//  Message.swift
//  Labour Choice
//
//  Created by Umair on 10/07/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import Foundation
import ObjectMapper

class Messages: Mappable {

    var messages = [Message]()
    var badgeValue: Int = 0
    var totalParticipant: Int = 0
    var totalMessages: Int = 0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        messages                <- map["messages"]
        badgeValue              <- map["unReadMessagesCount"]
        totalParticipant        <- map["totalParticipant"]
        totalMessages           <- map["messageCount"]
        postMapping()
    }

    func postMapping() {
        // Reverse the array
        // messages = messages.reversed()
    }
}

class Message : NSObject, Mappable {

    var id = ""
    var createdAt: CGFloat = 1518155443
    var isRead = false
    var title = ""
    var body = ""
    var senderId = ""
    var userId = ""
    var formattedDate = 0.0
    var senderType = 0
    var receiverType = 0
    
    var updatedAt = ""
    var createdAtString = ""
    var jobId = ""
    var threadId = ""
    var messageType = ""
    var senderName = ""
    var senderImageUrl = ""
    var profileImage = #imageLiteral(resourceName: "circle")
    //var helper = Mapper<MMUser>().map(JSON: [:])!

    let dateFormatter = DateFormatter()

    required init?(map: Map) {
        dateFormatter.dateFormat = "MMM d, h:mm a"
        dateFormatter.locale = Locale.current
        dateFormatter.timeZone = TimeZone(identifier: TimeZone.current.identifier)
    }

    func mapping(map: Map) {
        id                      <- map["id"]
        senderId                <- map["spAccountId"]
        userId                  <- map["driverAccountId"]
        createdAt               <- map["createdAt"]
        title                    <- map["title"]
        body                    <- map["message"]
        isRead                  <- map["isRead"]
        formattedDate           <- map["timePassed"]
        senderType              <- map["senderType"]
        receiverType            <- map["receiverType"]
        
        createdAtString         <- map["createdAtString"]
        updatedAt               <- map["updatedAt"]
        jobId                   <- map["jobId"]
        threadId                <- map["threadId"]
        messageType             <- map["messageType"]
        senderImageUrl          <- map["senderImage"]
        senderName              <- map["senderName"]

        //postMapping()
    }

    func postMapping() {

//        if let x = Double("\(createdAt)") {
//            formattedDate = timeStringFromUnixTime(unixTime: x)
//        }
    }

    func timeStringFromUnixTime(unixTime: Double) -> String {
        let date = Date(timeIntervalSince1970: unixTime)

        // Returns date formatted as 12 hour time.
        return dateFormatter.string(from: date)
    }
}

class SocketMessage: Mappable {

    var message = Mapper<Message>().map(JSON: [:])!

    required init?(map: Map) {
    }

    func mapping(map: Map) {
        message         <- map["resource"]
    }
}

