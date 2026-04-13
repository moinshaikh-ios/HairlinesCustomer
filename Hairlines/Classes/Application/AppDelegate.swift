//
//  AppDelegate.swift
//  Boon4
//
//  Created by Mac on 18/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import UserNotifications
import IQKeyboardManagerSwift
import GoogleMaps
import GooglePlaces
import CoreData
import GoogleSignIn
import ObjectMapper
//import Fabric
import Crashlytics
import SlideMenuControllerSwift
import Stripe
import PushKit
import CallKit
import TwilioVoice

import FBSDKCoreKit
import FBSDKLoginKit
import FacebookCore
import FacebookLogin
import AWSS3
//import FirebaseCore

protocol ApplicationMainDelegate {
    func didBecomeActive()
    func didReceiveNewMessageEvent(message: Message)
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication)
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication)
    func didRecievejobTimeOutEvent(data: UserPushNotitfication)
    func didRecieveSpOnWayEvent(data: UserPushNotitfication)
    func didRecieveSpArrivedEvent(data: UserPushNotitfication)
    func didRecieveSpStartJobEvent(data: UserPushNotitfication)
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication)
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication)
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication)
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication)
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication)
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication)
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication)
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication)
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication)
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication)
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication)
    
}

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    var window: UIWindow?
    var delegate: ApplicationMainDelegate?
    var packageId = 0
    var topController = UIViewController()
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        //UserDefaults.standard.set("3CB26F3B009F6C6389762314C6A2402EA3C1B8A39FCE4FF2C53AE8668B087E34", forKey: kDeviceToken) // will be purdge
        
        if UserDefaults.standard.bool(forKey: kRemoveCookies) {
            Utility.removeCookies()
        }
        
        // Overrideing Dark Mode
        if #available(iOS 13.0, *) {
            window?.overrideUserInterfaceStyle = .light
        }
        
        
        
        
        User.shared.isFirstLaunchAfterKill = true
        setupLibraries()
        setupPushNotification(application: application)
        setupRootViewController()
        SocketIOManager.sharedInstance.delegate = self
        application.applicationIconBadgeNumber = 0
        //        if let tt = UserDefaults.standard.object(forKey: "AppLanguage") as? String {
        //            User.shared.languageCode = tt
        //        }
        
        
        //        if User.shared.languageCode.isEmpty {
        //            let navController = CustomLargeNavigationController()
        //            let selectLanguageViewController = SelectLanguageViewController()
        //            selectLanguageViewController.isShownOnLaunch = true
        //            navController.setupAppThemeNavigationBar()
        //            navController.viewControllers = [selectLanguageViewController]
        //
        //            if UIApplication.shared.keyWindow != nil {
        //                UIApplication.shared.keyWindow!.replaceRootViewControllerWith(navController, animated: true, completion: nil)
        //
        //            } else {
        //                self.window?.rootViewController = navController
        //                self.window?.makeKeyAndVisible()
        //            }
        //
        //        } else {
        //            self.setupRootViewController()
        //        }
        
        
        //SDKApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        ApplicationDelegate.shared.application(
                    application,
                    didFinishLaunchingWithOptions: launchOptions
                )
        return true
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
        SocketIOManager.sharedInstance.resetSocket()
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
        
        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) == true && SocketIOManager.sharedInstance.socket?.status != .connected && SocketIOManager.sharedInstance.socket?.status != .connecting && !SocketIOManager.sharedInstance.isConnectingSocket
        {
            SocketIOManager.sharedInstance.establishConnection()
        }
        
        SocketIOManager.sharedInstance.delegate = self
        delegate?.didBecomeActive()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        SocketIOManager.sharedInstance.resetSocket()
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
    
    
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        
        //        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 2) {
        //            if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) {
        //                if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.sendItems.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.sendItems)
        //                        }
        //                    }
        //
        //                } else if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.myPacakges.rawValue)" {
        //
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.myPacakges)
        //                        }
        //                    }
        //
        //                } else if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.help.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.help)
        //                        }
        //                    }
        //
        //                } else if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.language.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.language)
        //                        }
        //                    }
        //
        //                }
        //
        //            } else {
        //
        //                if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedOutLeftMenu.sendItems.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedOutLeftMenu.sendItems)
        //                        }
        //                    }
        //
        //                } else if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedOutLeftMenu.help.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedOutLeftMenu.help)
        //                        }
        //                    }
        //
        //                } else if shortcutItem.type == "\(Bundle.main.bundleIdentifier ?? "").\(LoggedOutLeftMenu.language.rawValue)" {
        //
        //                    if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
        //
        //                        if rootVC.isKind(of: SlideMenuController.self) {
        //                            ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedOutLeftMenu.language)
        //                        }
        //                    }
        //
        //                }
        //            }
        //        }
    }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        //return GIDSignIn.sharedInstance().handle(url as URL?, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String, annotation: options[UIApplication.OpenURLOptionsKey.annotation])
        //return GIDSignIn.sharedInstance()?.handle(url) ?? false
        
        
        //////////
        //let googleDidhandle = GIDSignIn.sharedInstance()?.handle(url, sourceApplication: options[.sourceApplication] as? String, annotation: options[.annotation])
        
        //let googleDidhandle = GIDSignIn.sharedInstance()?.handle(url)
            
        
        /*let facebookDidHandle = ApplicationDelegate.shared.application(app, open: url, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String, annotation: options[UIApplication.OpenURLOptionsKey.annotation])
        
        //let facebookDidHandle = SDKApplicationDelegate.shared.application(app, open: url, options: options)
        
        return facebookDidHandle //|| googleDidhandle!*/
        
        ApplicationDelegate.shared.application(
            app,
            open: url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation]
        )

    }
    
    // MARK: - Private Methods
    
    func setupPushNotification(application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        application.registerForRemoteNotifications()
        UNUserNotificationCenter.current().delegate = self
        UIApplication.shared.applicationIconBadgeNumber = 0
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        
        center.requestAuthorization(options:[.badge, .alert, .sound]) { (granted, error) in
            // Enable or disable features based on authorization.
        }
    }
    
    func setupLibraries() {
        //Fabric.with([Crashlytics.self])
        // IQKeyBoard
        IQKeyboardManager.shared.isEnabled = true
        
//        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.enableAutoToolbar = true
      
        // Google Maps
        GMSPlacesClient.provideAPIKey(kGoogleApiKey)
        GMSServices.provideAPIKey(kGoogleApiKey)
        //        GIDSignIn.sharedInstance().clientID = "367685144533-a7hpt0g61scmh8vmbm1asaah7o34c81u.apps.googleusercontent.com"
        
        //STPPaymentConfiguration.shared().publishableKey = kStripeKey
        STPAPIClient.shared().publishableKey = kStripeKey
        setUpAWS()
        //FirebaseApp.configure()
    }
    
    
     //MARK:- AWS SetUp
        func setUpAWS(){
            
            //Using Open mode
            let credentialsProvider = AWSStaticCredentialsProvider(accessKey: AWSAccesskey, secretKey: AWSSecretKey)
            let configuration = AWSServiceConfiguration.init(region: AWSRegionType.USWest2, credentialsProvider: credentialsProvider)
            AWSServiceManager.default().defaultServiceConfiguration = configuration
            
        }
    
    func setupRootViewController() {
        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) == true {
            User.shared.isLoggedIn = true
            Utility.setupHomeViewController()
            
        } else {
            Utility.setupLoginAsRootViewController()
        }
        
        UIApplication.shared.keyWindow!.backgroundColor = UIColor.white
    }
    
    func logOut() {
        APIClient.shared.logOut { (result, error) in
            
            if error == nil {
                User.shared.isLoggedIn = false
                UserDefaults.standard.removeObject(forKey: kIsUserLoggedIn)
                UserDefaults.standard.removeObject(forKey: kIsGuestUserLoggedIn)
                UserDefaults.standard.removeObject(forKey: kFacilitiesUpdated)
                UserDefaults.standard.removeObject(forKey: kSignupLocationSetting)
                SocketIOManager.sharedInstance.resetSocket()
                Utility.setupLoginAsRootViewController()
                self.unregisterFromTwilio()
            }
        }
    }
    
    
    
    func reject(data: UserPushNotitfication) {
        goToJobRejectionVC(data)
        
//        let navigationController = UINavigationController()//CustomLargeNavigationController()
//        navigationController.setupAppThemeNavigationBar()
//
//        let suggestedMoversViewController = SuggestedMoversViewController()
//        suggestedMoversViewController.jobId = data.jobId
//
//        navigationController.viewControllers = [suggestedMoversViewController]
//        suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
//
//        let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
//        let topVC = visibleVC?.topMostViewController()
//
//        if let topViewController = topVC {
//            if topViewController.isKind(of: SuggestedMoversViewController.self) {
//                return
//            }
//        }
//
//        topVC?.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        
    }
    
    func jobCompletedPopupVC(_ data: UserPushNotitfication) {
        
        guard !data.spProfileId.isEmpty && !data.jobId.isEmpty else {
            print("Error, Data missing in notification")
            return
        }
        
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            let visibleViewController = Utility.getVisibleViewController(self.window?.rootViewController)
            let jobCompletedPopupViewController = JobCompletedPopupViewController()
            jobCompletedPopupViewController.dataSource.jobId = data.jobId
            jobCompletedPopupViewController.dataSource.spProfileId = data.spProfileId
            jobCompletedPopupViewController.dataSource.name = data.completeJobName
            jobCompletedPopupViewController.dataSource.avgRating = data.completeJobAvgRating
            jobCompletedPopupViewController.dataSource.profileImage = data.completeJobProfileImage
            jobCompletedPopupViewController.dataSource.gratuities = data.gratuities
            jobCompletedPopupViewController.delegate = self
            
            jobCompletedPopupViewController.modalPresentationStyle = .overCurrentContext
            
            let topMostViewController = (visibleViewController?.topMostViewController())!
            self.topController = topMostViewController
            topMostViewController.present(jobCompletedPopupViewController, animated: true, completion: nil)
        }
    }
    
    fileprivate func goToJobRejectionVC(_ data: UserPushNotitfication) {
        //        let navigationController = UINavigationController()//CustomLargeNavigationController()
        //        navigationController.setupAppThemeNavigationBar()
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            let jobRejectedVC = JobRejectedViewController()
            jobRejectedVC.message = data.message
            jobRejectedVC.jobId = data.jobId
            jobRejectedVC.delegate = self
            jobRejectedVC.modalPresentationStyle = .overCurrentContext
            let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
            let topVC = visibleVC?.topMostViewController()
            
            if let topViewController = topVC {
                if topViewController.isKind(of: SuggestedMoversViewController.self) {
                    return
                }
            }
            topVC?.present(jobRejectedVC, animated: false, completion: nil)
        }
    }
    
    func timeOut(data: UserPushNotitfication) {
        goToJobRejectionVC(data)
    }
    
    func openJobDetails(packageId:String, name: String = "", ProfileImage: String = "", ShouldOPenChat:Bool = false) {
                
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            
            let navigationController = UINavigationController()///CustomLargeNavigationController()
            navigationController.setupAppThemeNavigationBar()
            
            if ShouldOPenChat {
                let customChatViewController = CustomChatViewController()
                customChatViewController.jobId = packageId
                customChatViewController.userName = name
                customChatViewController.userImage = ProfileImage
                
                navigationController.viewControllers = [customChatViewController]
                customChatViewController.addCustomCrossButton(isLargeNavigation: true)
                
                let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
                let topVC = visibleVC?.topMostViewController()
                
                if let topViewController = topVC
                {
                    if topViewController.isKind(of: CustomChatViewController.self) {
                        return
                    }
                    
                    if let jobDetailVC = topViewController as? JobDetailsViewController {
                        customChatViewController.updateCountBlock = {
                            jobDetailVC.loadData()
                        }
                    }
                }
                topVC?.present(navigationController, animated: true, completion: nil)
                
            } else {
                
                let jobDetailsViewController = JobDetailsViewController()
                jobDetailsViewController.jobId = packageId
                
                navigationController.viewControllers = [jobDetailsViewController]
                jobDetailsViewController.addCustomCrossButton(isLargeNavigation: true)
                
                let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
                let topVC = visibleVC?.topMostViewController()
                
                if let topViewController = topVC {
                    if topViewController.isKind(of: JobDetailsViewController.self) || topViewController.isKind(of: CustomChatViewController.self) {
                        return
                    }
                }
                topVC?.present(navigationController, animated: true, completion: nil)
            }
            
            
        }
        //}
        
    }
    
    
    // MARK: - Push Notifications
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let deviceTokenString = deviceToken.reduce("", {$0 + String(format: "%02X", $1)})
        print(deviceTokenString)
        User.shared.deviceToken = deviceTokenString
        UserDefaults.standard.set(deviceTokenString, forKey: kDeviceToken)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register push notification \(error)")
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("Did Recive push notification:  \(response.notification.request.content.userInfo)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            
            if let notification = response.notification.request.content.userInfo["aps"] as? NSDictionary {
                print(notification)
                
                if let data = Mapper<UserPushNotitfication>().map(JSONObject: notification) {
                    if data.type == NotificationType.spOfferAccepted.rawValue {
                        self.delegate?.didRecieveSpOfferAcceptedEvent(data: data)
                        
                    } else if data.type == NotificationType.spOfferRejected.rawValue {
                        self.delegate?.didRecieveSpOfferRejectedEvent(data: data)
                        
                        self.reject(data: data)
                        
                    }  else if data.type == NotificationType.spOnWay.rawValue {
                        self.delegate?.didRecieveSpOnWayEvent(data: data)
                        
                    } else if data.type == NotificationType.spArrived.rawValue {
                        self.delegate?.didRecieveSpArrivedEvent(data: data)
                        
                    } else if data.type == NotificationType.spStartJob.rawValue {
                        self.delegate?.didRecieveSpStartJobEvent(data: data)
                        
                    } else if data.type == NotificationType.spCompleteJob.rawValue {
                        self.delegate?.didRecieveSpCompleteJobEvent(data: data)
                        self.jobCompletedPopupVC(data)
                        
                    } else if data.type == NotificationType.spCancelJob.rawValue {
                        self.delegate?.didRecieveSpCancelJobEvent(data: data)
                        
                    } else if data.type == NotificationType.spPauseJob.rawValue {
                        self.delegate?.didRecieveSpPauseJobEvent(data: data)
                        
                    } else if data.type == NotificationType.spResumeJob.rawValue {
                        self.delegate?.didRecieveSpResumeJobEvent(data: data)
                        
                    } else if data.type == NotificationType.spAddLineItem.rawValue {
                        self.delegate?.didRecieveSpAddLineItemEvent(data: data)
                        
                    } else if data.type == NotificationType.spConsultService.rawValue {
                        self.delegate?.didRecieveSpConsultServiceEvent(data: data)
                        
                    } else if data.type == NotificationType.spDeleteLineItem.rawValue {
                        self.delegate?.didRecieveSpDeleteLineItemEvent(data: data)
                    }
                    else if data.type == NotificationType.spEditLineItem.rawValue {
                        self.delegate?.didRecieveSpUpdateLineItemEvent(data: data)
                    }
                    else if data.type == NotificationType.newMessage.rawValue || data.type == ""
                    {
                        self.openJobDetails(packageId: data.jobId,name: data.spName,ProfileImage: data.image,ShouldOPenChat: true)
                    }
                    else if data.type == NotificationType.unregisterFromTwilio.rawValue {
                        self.unregisterFromTwilio()
                    }
                    else if data.type == NotificationType.adminCompleteJob.rawValue {
                        self.delegate?.didRecieveAdminCompleteJobEvent(data: data)
                    } else if data.type == NotificationType.notificationFromAdmin.rawValue {
                        self.delegate?.didRecieveNotificationFromAdminEvent(data: data)
                    } else if data.type == NotificationType.jobTimeOut.rawValue {
                        
                        self.delegate?.didRecievejobTimeOutEvent(data: data)
                        self.timeOut(data: data)
                    }
                }
            }
        }
        
        center.removeAllDeliveredNotifications()
        completionHandler()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        //if UIApplication.shared.applicationState !=  .active {
        completionHandler([.alert, .sound])
        //}
        
    }
    
    
    // MARK: - Twilio
    
    let accessTokenEndpoint = "/accessToken"
    let twimlParamTo = "to"
    
    var identity: String? {
        return User.shared.id
    }
    
    var toCallerID: String?
    
    var voiceCalldelegate: TwilioVoiceCallDelegate?
    
    var deviceTokenString: String?
    
    var voipRegistry: PKPushRegistry = PKPushRegistry.init(queue: DispatchQueue.main)
    var incomingPushCompletionCallback: (()->Swift.Void?)? = nil
    
    var callKitCompletionCallback: ((Bool)->Swift.Void?)? = nil
    var audioDevice: TVODefaultAudioDevice = TVODefaultAudioDevice()
    var activeCallInvites: [String: TVOCallInvite]! = [:]
    var activeCalls: [String: TVOCall]! = [:]
    
    // activeCall represents the last connected call
    var activeCall: TVOCall? = nil
    
    var callKitProvider: CXProvider
    var callKitCallController: CXCallController
    var userInitiatedDisconnect: Bool = false
    
    
    /*
     Custom ringback will be played when this flag is enabled.
     When [answerOnBridge](https://www.twilio.com/docs/voice/twiml/dial#answeronbridge) is enabled in
     the <Dial> TwiML verb, the caller will not hear the ringback while the call is ringing and awaiting
     to be accepted on the callee's side. Configure this flag based on the TwiML application.
     */
    var playCustomRingback: Bool = false
    var ringtonePlayer: AVAudioPlayer? = nil
    
    var lastCallData: TwillioCallData?
    
    override  init() {
        // Initilize identity of user
   
        let configuration = CXProviderConfiguration(localizedName: "HairLines")
        configuration.maximumCallGroups = 1
        configuration.maximumCallsPerCallGroup = 1
        if let callKitIcon = UIImage(named: "iconMask80") {
            configuration.iconTemplateImageData = callKitIcon.pngData()
        }
        
        callKitProvider = CXProvider(configuration: configuration)
        callKitCallController = CXCallController()
        
        super.init()
        
        configureTwilio()
    }
    
    deinit {
        // CallKit has an odd API contract where the developer must call invalidate or the CXProvider is leaked.
        callKitProvider.invalidate()
    }
    
    func configureTwilio() {
        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) &&
            !UserDefaults.standard.bool(forKey: kIsGuestUserLoggedIn) {
            registerVOIP()
            callKitProvider.setDelegate(self, queue: nil)
            TwilioVoice.audioDevice = audioDevice
        } else {
            // In cases this is happening
            unregisterFromTwilio()
        }
    }
}

extension AppDelegate: SocketIOManagerDelegate, JobCompletedPopupViewControllerDelegate {
    
    func didRecieveSpConsultService(data: UserPushNotitfication) {
        delegate?.didRecieveSpConsultServiceEvent(data: data)
    }
    
    func didRecievejobTimeOut(data: UserPushNotitfication) {
        delegate?.didRecievejobTimeOutEvent(data: data)
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            let visibleViewController = Utility.getVisibleViewController(self.window?.rootViewController)
            
            let jobRejectedViewController = JobRejectedViewController()
            jobRejectedViewController.message = data.message
            jobRejectedViewController.jobId = data.jobId
            jobRejectedViewController.delegate = self
            jobRejectedViewController.modalPresentationStyle = .overCurrentContext
            
            let topMostViewController = (visibleViewController?.topMostViewController())!
            self.topController = topMostViewController
            
            topMostViewController.present(jobRejectedViewController, animated: true, completion: nil)
        }
    }
    
    
    func didReceiveNotificationFromAdmin(data: UserPushNotitfication) {
        delegate?.didRecieveAdminCompleteJobEvent(data: data)
    }
    
    
    func didTappedSubmitButton(rating: Int, viewController: UIViewController) {
        
    }
    
    // MARK: - SocketIOManagerDelegate
    
    func didReceiveNewMessage(message: Message) {
        
        if message.receiverType == 1
        {
            delegate?.didReceiveNewMessageEvent(message: message)
        }
        else
        {
            let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
            let topVC = visibleVC?.topMostViewController()
            
            if let topViewController = topVC {
                if topViewController.isKind(of: CustomChatViewController.self) {
                    delegate?.didReceiveNewMessageEvent(message: message)
                    return
                }
            }
            
            self.openJobDetails(packageId: message.jobId,name: message.senderName, ProfileImage: message.senderImageUrl, ShouldOPenChat: true)
        }
        
    }
    
    func didRecieveSpOfferAccepted(data: UserPushNotitfication) {
        delegate?.didRecieveSpOfferAcceptedEvent(data: data)
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            CreateJob.destroy()
            let visibleViewController = Utility.getVisibleViewController(self.window?.rootViewController)
            let jobAcceptedPopupViewController = JobAcceptedPopupViewController()
            jobAcceptedPopupViewController.dataSource.jobId = data.jobId
            jobAcceptedPopupViewController.dataSource.spProfileId = data.spProfileId
            jobAcceptedPopupViewController.dataSource.name = data.name
            jobAcceptedPopupViewController.dataSource.avgRating = data.avgRating
            jobAcceptedPopupViewController.dataSource.profileImage = data.profileImage
            jobAcceptedPopupViewController.message = data.message
            
            jobAcceptedPopupViewController.modalPresentationStyle = .overCurrentContext
            
            let topMostViewController = (visibleViewController?.topMostViewController())!
            self.topController = topMostViewController
            topMostViewController.present(jobAcceptedPopupViewController, animated: true, completion: nil)
        }
    }
    
    func didRecieveSpOfferRejected(data: UserPushNotitfication) {
        delegate?.didRecieveSpOfferRejectedEvent(data: data)
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            let visibleViewController = Utility.getVisibleViewController(self.window?.rootViewController)
            
            let jobRejectedViewController = JobRejectedViewController()
            jobRejectedViewController.message = data.message
            jobRejectedViewController.jobId = data.jobId
            jobRejectedViewController.delegate = self
            jobRejectedViewController.modalPresentationStyle = .overCurrentContext
            
            let topMostViewController = (visibleViewController?.topMostViewController())!
            self.topController = topMostViewController
            
            topMostViewController.present(jobRejectedViewController, animated: true, completion: nil)
        }
    }
    
    func didRecieveSpOnWay(data: UserPushNotitfication) {
        delegate?.didRecieveSpOnWayEvent(data: data)
    }
    
    func didRecieveSpArrived(data: UserPushNotitfication) {
        delegate?.didRecieveSpArrivedEvent(data: data)
    }
    
    func didRecieveSpStartJob(data: UserPushNotitfication) {
        delegate?.didRecieveSpStartJobEvent(data: data)
    }
    
    func didRecieveSpCompleteJob(data: UserPushNotitfication) {
        delegate?.didRecieveSpCompleteJobEvent(data: data)
        
        jobCompletedPopupVC(data)
        
    }
    
    func didRecieveSpCancelJob(data: UserPushNotitfication) {
        delegate?.didRecieveSpCancelJobEvent(data: data)
        
        let when = DispatchTime.now() + 1.0
        
        DispatchQueue.main.asyncAfter(deadline: when) {
            let visibleViewController = Utility.getVisibleViewController(self.window?.rootViewController)
            
            
            let jobRejectedViewController = JobRejectedViewController()
            jobRejectedViewController.delegate = self
            jobRejectedViewController.message = data.message
            jobRejectedViewController.jobId = data.jobId
            
            jobRejectedViewController.modalPresentationStyle = .overCurrentContext
            
            let topMostViewController = (visibleViewController?.topMostViewController())!
            self.topController = topMostViewController
            
            topMostViewController.present(jobRejectedViewController, animated: true, completion: nil)
        }
    }
    
    func didRecieveSpResumeJob(data: UserPushNotitfication) {
        delegate?.didRecieveSpResumeJobEvent(data: data)
    }
    
    func didRecieveSpPauseJob(data: UserPushNotitfication) {
        delegate?.didRecieveSpPauseJobEvent(data: data)
    }
    
    func didRecieveSpLocationTracking(data: UserPushNotitfication) {
        delegate?.didRecieveSpLocationTrackingEvent(data: data)
    }
    
    func didRecieveSpAddLineItem(data: UserPushNotitfication) {
        delegate?.didRecieveSpAddLineItemEvent(data: data)
    }
    func didRecieveSpUpdateLineItem(data: UserPushNotitfication) {
        delegate?.didRecieveSpUpdateLineItemEvent(data: data)
    }
    
    
    func didRecieveSpDeleteLineItem(data: UserPushNotitfication) {
        delegate?.didRecieveSpDeleteLineItemEvent(data: data)
    }
    
    func socketConnectedEvent() {
        
    }
    func didRecieveAdminCompleteJob(data: UserPushNotitfication) {
        delegate?.didRecieveAdminCompleteJobEvent(data: data)
    }
    
}

extension AppDelegate: RejectPopupViewControllerDelegate {
    func didTappedContinueButton(viewController: JobRejectedViewController) {
        
        let navigationController = UINavigationController()//CustomLargeNavigationController()
        navigationController.setupAppThemeNavigationBar()
        
        let suggestedMoversViewController = SuggestedMoversViewController()
        suggestedMoversViewController.jobId = CreateJob.shared().jobId
        navigationController.viewControllers = [suggestedMoversViewController]
        suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
        
        let visibleVC = Utility.getVisibleViewController(self.window?.rootViewController!)
        let topVC = visibleVC?.topMostViewController()
        
        if let topViewController = topVC {
            if topViewController.isKind(of: SuggestedMoversViewController.self) {
                return
            }
        }
        
        topVC?.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
        
    }
    
    
}
