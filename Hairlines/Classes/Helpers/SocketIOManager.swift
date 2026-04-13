//
//  SocketIOManager.swift
//  Help Connect
//
//  Created by Umair Afzal on 09/01/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import Foundation
import SocketIO
import ObjectMapper

protocol SocketIOManagerDelegate {
    func socketConnectedEvent()
    func didReceiveNewMessage(message: Message)
    func didRecieveSpOfferAccepted(data:UserPushNotitfication)
    func didRecieveSpOfferRejected(data:UserPushNotitfication)
    func didRecievejobTimeOut(data:UserPushNotitfication)
    func didRecieveSpOnWay(data:UserPushNotitfication)
    func didRecieveSpArrived(data:UserPushNotitfication)
    func didRecieveSpStartJob(data:UserPushNotitfication)
    func didRecieveSpCompleteJob(data:UserPushNotitfication)
    func didRecieveSpCancelJob(data:UserPushNotitfication)
    func didRecieveSpResumeJob(data:UserPushNotitfication)
    func didRecieveSpPauseJob(data:UserPushNotitfication)
    func didRecieveSpLocationTracking(data:UserPushNotitfication)
    func didRecieveSpAddLineItem(data:UserPushNotitfication)
    func didRecieveSpUpdateLineItem(data:UserPushNotitfication)
    func didRecieveSpConsultService(data:UserPushNotitfication)
    func didRecieveSpDeleteLineItem(data:UserPushNotitfication)
    func didReceiveNotificationFromAdmin(data: UserPushNotitfication)
}

class SocketIOManager: NSObject {
    
    static let sharedInstance = SocketIOManager()
    var delegate: SocketIOManagerDelegate?
    var dateFormatter = DateFormatter()
    var socketManager: SocketManager?
    var socket: SocketIOClient?
    let appDelegate = UIApplication.shared.delegate as? AppDelegate
    var isConnectingSocket = false



    override init() {
        super.init()
        dateFormatter.dateFormat = "dd-MM-yyyy, hh:mm a"
        initializeSocket()
    }
    
    func initializeSocket() {
        
        print("Initializing Socket.....................")
        //socketManager = SocketManager(socketURL: URL(string: kSocketUrl)!, config: [.log(false), .compress, .forceNew(true)])
        let cstorage = HTTPCookieStorage.shared
        let cookies = cstorage.cookies(for: URL(string: kBaseUrl)!)
        socketManager = SocketManager(socketURL: URL(string: kSocketUrl)!, config: [.log(false), .compress, .forceNew(true), .cookies(cookies ?? []), .reconnects(true), .reconnectWait(5), .secure(false)])
        
        socket = socketManager?.defaultSocket
        //socket?.manager?.reconnects = true
        observeSocketClientEvents()
        establishConnection()
        
        
    }

    
    func establishConnection() {
        
        print("establish Socket Connection .....................")
        
        if socket == nil {
            initializeSocket()
            
        } else if socket?.status != .connected && !isConnectingSocket && socket?.status != .connecting && UserDefaults.standard.bool(forKey: kIsUserLoggedIn) {
            isConnectingSocket = true
            print("Connecting Socket.....................")
            socket?.connect()
        }
    }
    
    func resetSocket() {
        print("resetSocket")
        socket?.disconnect()
        removeSocketClientEvents()
        socket?.removeAllHandlers()
        socket = nil
    }
    
    func removeAllEvents() {
        print("removeAllSocketEvents")
        
        for socketEvent in NotificationType.allCases {
            socket?.off(socketEvent.rawValue)
        }
    }
        


    func observeAllEvents() {
        debugPrint("Observe all socket events")
        observeJobNotificationEvent()
        observeNewMessageEvent()
        observeCustomNotificationEvent()
        observeNotificationFromAdminEvent()
    }
    
    // MARK: - SocketEventObserver Methods
    
    
    func removeSocketClientEvents(){
        print("removeAllSocketClientEvents")
        socket?.off(clientEvent: .connect)
        socket?.off(clientEvent: .error)
        socket?.off(clientEvent: .disconnect)
        socket?.off(clientEvent: SocketClientEvent.reconnect)
    }
    

    func observeSocketClientEvents() {
        
        socket?.on(clientEvent: .connect) {data, ack in
            self.isConnectingSocket = false
            self.observeAllEvents()
            print(data)
            print("socket connected")
            self.showConnectionMessage(message: "socket connected")
        }
        
        socket?.on(clientEvent: .error) { [weak self] (data, eck) in
            print(data)
            print("socket error")
            self?.isConnectingSocket = false
            self?.removeAllEvents()
        }
        
        socket?.on(clientEvent: .disconnect) { (data, eck) in
            print(data)
            print("socket disconnect")
            self.isConnectingSocket = false
            self.removeAllEvents()
            self.showConnectionMessage(message: "Socket Disconnected")
        }
        
        socket?.on(clientEvent: SocketClientEvent.reconnect) { (data, eck) in
            print(data)
            if self.socket?.status != .connected && self.socket?.status != .connecting && self.isConnectingSocket && UserDefaults.standard.bool(forKey: kIsUserLoggedIn) {
                self.isConnectingSocket = false
            }

            print("socket reconnect")
        }
    }
    
    func observeJobNotificationEvent() {
        
        socket?.on(NotificationType.spOfferAccepted.rawValue) { (dataArray, ack) in
            print("Socket Event: spOfferAccepted \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpOfferAccepted(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spOfferRejected.rawValue) { (dataArray, ack) in
            print("Socket Event: spOfferRejected \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpOfferRejected(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.jobTimeOut.rawValue) { (dataArray, ack) in
            print("Socket Event: spJobTimeOut \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecievejobTimeOut(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spOnWay.rawValue) { (dataArray, ack) in
            print("Socket Event: spOnWay \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpOnWay(data: data)
                }
            }
        }
        
        
        socket?.on(NotificationType.spArrived.rawValue) { (dataArray, ack) in
            print("Socket Event: spArrived \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpArrived(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spStartJob.rawValue) { (dataArray, ack) in
            print("Socket Event: spStartJob \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpStartJob(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spCompleteJob.rawValue) { (dataArray, ack) in
            print("Socket Event: spCompleteJob \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpCompleteJob(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spCancelJob.rawValue) { (dataArray, ack) in
            print("Socket Event: spCancelJob \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpCancelJob(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spResumeJob.rawValue) { (dataArray, ack) in
            print("Socket Event: spResumeJob \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpResumeJob(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spPauseJob.rawValue) { (dataArray, ack) in
            print("Socket Event: spPauseJob \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpPauseJob(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spLocationTracking.rawValue) { (dataArray, ack) in
            print("Socket Event: spLocationTracking \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    self.delegate?.didRecieveSpLocationTracking(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spAddLineItem.rawValue) { (dataArray, ack) in
            print("Socket Event: spAddLineItem \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.spAddLineItem.rawValue)
                    self.delegate?.didRecieveSpAddLineItem(data: data)
                }
            }
        }
        socket?.on(NotificationType.spConsultService.rawValue) { (dataArray, ack) in
            print("Socket Event: spConsultService \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.spConsultService.rawValue)
                    self.delegate?.didRecieveSpConsultService(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spDeleteLineItem.rawValue) { (dataArray, ack) in
            print("Socket Event: spDeleteLineItem \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpDeleteLineItem(data: data)
                }
            }
        }
        
        socket?.on(NotificationType.spEditLineItem.rawValue) { (dataArray, ack) in
            print("Socket Event: spEditLineItem \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.generalNotifications.rawValue)
                    self.delegate?.didRecieveSpUpdateLineItem(data: data)
                }
            }
        }
    }


    //customNotification
    
    
    func observeNotificationFromAdminEvent() {
        
        socket?.on(NotificationType.notificationFromAdmin.rawValue) { (dataArray, ack) in
            print("Socket Event: notificationFromAdmin \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                    
                    Utility.showInAppNotification(title: data.appTitle, message: data.message, identifier: NotificationType.notificationFromAdmin.rawValue)
                    self.delegate?.didRecieveSpDeleteLineItem(data: data)
                    
                }
            }
        }
    }
    
    func observeCustomNotificationEvent() {
        
        socket?.on(NotificationType.customNotification.rawValue) { (dataArray, ack) in
            print("Socket Event: customNotification \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event["socket"] as? NSDictionary {
                if let _ = Mapper<UserPushNotitfication>().map(JSONObject: socketData) {
                }
            }
        }
    }
    
    func sendMessage(message: String, jobId: String, reciverId: Int) {
        
        //let data = ["body": message, "jobId": jobId] as [String : AnyObject]
        let data = ["body": message, "jobId": jobId, "senderUserType": "user", "receiverUserType": "sp", "senderUserId": User.shared.id] as [String : AnyObject]
        
        socket?.emitWithAck(NotificationType.messageSendingKey.rawValue, data).timingOut(after: 10) {ack in
            print("Chat Message Sent")
            
            if ack.count > 0 {
                
                if let ackn = ack[0] as? NSDictionary {
                    print(ackn as AnyObject)

                    if let data = Mapper<SocketMessage>().map(JSONObject: ackn) {
                        print(data)

                        self.delegate?.didReceiveNewMessage(message: data.message)
                    }
                }
            }
        }
    }
    
    func observeNewMessageEvent() {
        
        socket?.on(NotificationType.newMessage.rawValue) { (dataArray, ack) in
            print("Socket Event: New Message \(dataArray[0])")
            
            if let event = dataArray[0] as? NSDictionary, let socketData = event[kSocketKey] as? NSDictionary {
                
                if let data = Mapper<SocketMessage>().map(JSONObject: socketData) {
                    
                    if data.message.senderType == SenderType.sp.rawValue {
                        let resource = ["resource":["jobId": data.message.jobId, "type": NotificationType.newMessage.rawValue, "senderName": data.message.senderName]]
                        let userInfo = ["aps":resource]
                        Utility.showInAppNotification(title: data.message.title, message: data.message.body, identifier: "SomeDummyIdentifier", userInfo: userInfo)
                        self.delegate?.didReceiveNewMessage(message: data.message)
                        //self.markMessageAsDelivered(messageId: data.message.id)
                    } else {
                        //self.markMessageAsRead(messageId: data.message.id)
                    }
                }
            }
        }
    }
    
    func markMessageAsRead(messageId: String) {
        socket?.emit("markAsRead",  ["id": messageId])
    }
    
    func markMessageAsDelivered(messageId: Int) {
        socket?.emit("messageDeliveredKey",  ["id": messageId])
    }
    
    func markNotificationAsRead(notificationId: String) {
        User.shared.notificationBadge -= 1
        socket?.emit("readNotification",  ["notificationId": notificationId])
    }
    
    func startRideTracking(packageId: String) {
        socket?.emit("spStartTracking",  ["jobId": packageId])
    }
    
    func stopRideTracking(packageId: String) {
        socket?.emit("spStopTracking",  ["jobId": packageId])
    }

    func markRatingAsShowed(packageId: Int) {
        socket?.emit("ratingReminderReceived",  ["packageId": packageId])
    }
    
    func showConnectionMessage(message: String) {
//        let visibleNavController = Utility.getVisibleViewController(appDelegate?.window?.rootViewController)
//        let topController = (visibleNavController?.topMostViewController())!
//        NSError.showErrorWithMessage(message: message, viewController: topController)
    }
}
