//
//  Utility.swift
//  passManager
//
//  Created by Umair on 6/19/17.
//  Copyright © 2017 Umair. All rights reserved.
//

import Foundation
import UIKit
import MapKit
import Alamofire
import SocketIO
import ObjectMapper
import GoogleMaps
import UserNotifications
import NVActivityIndicatorView
import SlideMenuControllerSwift
import SafariServices
import CoreLocation

@objc protocol RefreshControlDelegate {
    @objc func refreshDataButtonTapped()
}

typealias ReverseGeoCodeCompletionHandler = (_ address: String,_ state: String,_ city:String, _ country: String ,_ error: Error?) -> Void

protocol CaseCountable {
    static var caseCount: Int { get }
}

extension CaseCountable where Self: RawRepresentable, Self.RawValue == Int {
    internal static var caseCount: Int {
        var count = 0
        while let _ = Self(rawValue: count) {
            count += 1
        }
        return count
    }
}

class Utility : NSObject {

    static let locationManager = CLLocationManager()

    class func deviceUUID() -> String {
        return UIDevice.current.identifierForVendor?.uuidString ?? ""
    }

    class func getCurrentDeviceLanguage() -> String {

        if let language = Locale.current.languageCode {
            return language
        }

        return ""
    }

    class func saveStringToUserDefaults(_ value: String?, Key: String) {

        if value != nil {
            UserDefaults.standard.set(value, forKey: Key)
            UserDefaults.standard.synchronize()
        }
    }

    class func presentAlertOnViewController(_ title:String, message:String, viewController:UIViewController){

        let alertViewController = VTAlertViewController(title: title, message: message, style: .alert)
        let okAction = VTAlertAction(title: "Ok", style: .default) { (action) in
        }

        alertViewController.addAction(okAction)
        viewController.present(alertViewController, animated: true, completion: nil)
    }

    class func emptyTableViewMessage(message:String, viewController: UIViewController, tableView:UITableView) {
        let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: viewController.view.bounds.size.width, height: viewController.view.bounds.size.height))
        messageLabel.text = message
        messageLabel.textColor = UIColor.black
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = UIFont.appThemeFontWithSize(15.0)
        messageLabel.sizeToFit()

        tableView.backgroundView = messageLabel
        tableView.separatorStyle = .none
    }

    class func emptyTableViewMessageWithImage(image: UIImage, message: String, viewBackgroundColor: UIColor = UIColor.white, viewController: UIViewController, tableView: UITableView) {
        let noJobsView = NoJobsViews.instanceFromNib()
        noJobsView.imageView.image = image
        noJobsView.messageLabel.numberOfLines = 0
        noJobsView.imageView.contentMode = .scaleAspectFit
        noJobsView.messageLabel.text = message
        noJobsView.messageLabel.font = UIFont.appThemeFontWithSize(15.0)
        noJobsView.backgroundColor = viewBackgroundColor

        tableView.backgroundView = noJobsView
        tableView.separatorStyle = .none
    }

    class func emptyTableViewMessageWithButton(message:String, viewController: UIViewController, tableView: UITableView, buttonTitle: String, showImage:Bool, image:UIImage = UIImage()) {
        let noJobsView = NoHelpMateView.instanceFromNib()
        
        if showImage {
            noJobsView.topImageView.image = image
            noJobsView.topImageView.isHidden = false
        }
        
        let textRange = NSMakeRange(0, buttonTitle.count)
        let attributedText = NSMutableAttributedString(string: buttonTitle)
        
        attributedText.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: textRange)
        attributedText.addAttribute(NSAttributedString.Key.font, value: UIFont.appThemeMediumFontWithSize(14), range: textRange)
        attributedText.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.buttonPrimary(), range: textRange)
        
        noJobsView.requestButton.setAttributedTitle(attributedText, for: .normal)
        
      
        noJobsView.messageLabel.text = message
        noJobsView.delegate = (viewController as! NoHelpMateViewDelegate)

        tableView.backgroundView = noJobsView
        tableView.separatorStyle = .none
    }

    class func requestForLocation() {
        locationManager.requestWhenInUseAuthorization()
    }

    /**
     A method that will open google maps application if installed, otherwise it will open apple maps application. Make sure you have added comgooglemaps key under LSApplicationQueriesSchemes in your plist files.
     - parameter desitenationLat: Latitutde value for the desitination in string
     - parameter desitenationLong: Longtitude value for the desitination in string
     */

    class func openMapApplication(desitenationLat: String, desitenationLong: String) {

        if CLLocationManager.locationServicesEnabled() {

            switch CLLocationManager.authorizationStatus() {

            case .notDetermined, .restricted, .denied:
                locationManager.requestWhenInUseAuthorization()
                break

            case .authorizedAlways, .authorizedWhenInUse:

                if (UIApplication.shared.canOpenURL(NSURL(string:"comgooglemaps://")! as URL)) {
                    let urlSrs = "\(locationManager.location?.coordinate.latitude ?? 0),\(locationManager.location?.coordinate.longitude ?? 0)"
                    let urlDest = "\(desitenationLat),\(desitenationLong)"
                    let url1: NSURL = NSURL(string:"comgooglemaps://?saddr=\(urlSrs)&daddr=\(urlDest)&directionsmode=driving")!
                    UIApplication.shared.open(url1 as URL, options: [:], completionHandler: nil)

                } else {
                    let latitude: CLLocationDegrees = Double(desitenationLat)!
                    let longitude: CLLocationDegrees = Double(desitenationLong)!
                    let regionDistance:CLLocationDistance = 10000
                    let coordinates = CLLocationCoordinate2DMake(latitude, longitude)
                    let regionSpan = MKCoordinateRegion(center: coordinates, latitudinalMeters: regionDistance, longitudinalMeters: regionDistance)
                    let options = [MKLaunchOptionsMapCenterKey: NSValue(mkCoordinate: regionSpan.center),
                                   MKLaunchOptionsMapSpanKey: NSValue(mkCoordinateSpan: regionSpan.span)]

                    let placemark = MKPlacemark(coordinate: coordinates, addressDictionary: nil)
                    let mapItem = MKMapItem(placemark: placemark)
                    mapItem.name = "Place Name"
                    mapItem.openInMaps(launchOptions: options)
                }
            }
        }
    }

    /**
     A method that displays in app notifications like push notifications.
     - parameter title: The title for the notification
     - parameter message: The message for the notification
     - parameter identifier: An identifier to uniquely indentify the notification in AppDelegate
     - parameter userInfo: A dictionary containing the payload of notification

     */

    class func openMailApp(mailTo: String, cc: String = "") {

        if cc == "" {

            if let url = URL(string: "mailto:\(mailTo)") {
                UIApplication.shared.open(url)
            }

        } else {

            if let url = URL(string: "mailto:\(mailTo)?cc=\(cc)") {
                UIApplication.shared.open(url)
            }
        }
    }
    
    class func openSafariWith(Url url: String, viewController:UIViewController) {
        
        if let url = URL(string: url) {
            
            if #available(iOS 11.0, *) {
                let config = SFSafariViewController.Configuration()
                config.entersReaderIfAvailable = true
                let vc = SFSafariViewController(url: url, configuration: config)
                viewController.present(vc, animated: true)
                
            } else {
                // Fallback on earlier version
                    UIApplication.shared.open(url, options: [:])
            }
            
        }
    }

    class func showInAppNotification(title: String, message: String, identifier: String, userInfo: [AnyHashable: Any] = [:]) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = UNNotificationSound.default
        content.userInfo = userInfo
        let notificationTrigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: notificationTrigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    class func emptycollectionViewMessageWithImage(message:String, collectionView: UICollectionView) {
        let noJobsView = NoJobsViews.instanceFromNib()
        noJobsView.imageView.image = #imageLiteral(resourceName: "no_job")
        noJobsView.messageLabel.text = message
        noJobsView.messageLabel.font = UIFont.appThemeFontWithSize(15.0)

        collectionView.backgroundView = noJobsView
    }

    class func getScreenWidth() -> CGFloat {
        let screenSize: CGRect = UIScreen.main.bounds
        return screenSize.width
    }

    class func getScreenHeight() -> CGFloat {
        let screenSize: CGRect = UIScreen.main.bounds
        
        return screenSize.height
    }

    class func hasTopNotch() -> Bool {
        if #available(iOS 11.0,  *) {
            return UIApplication.shared.delegate?.window??.safeAreaInsets.top ?? 0 > 20
        }
        
        return false
    }
    
    class func isiphone5() -> Bool {

        if self.getScreenHeight() == 568 { // Iphone 5

            return true
        }
        return false
    }

    class func isiphone6() -> Bool {

        if self.getScreenHeight() == 667 { // Iphone 6/7
            return true
        }
        return false
    }

    class func isiphone6Plus() -> Bool {

        if self.getScreenHeight() == 736 { // Iphone 6+/ 7+
            return true
        }
        
        return false
    }

    class func isIphoneX() -> Bool {

        if UIDevice().userInterfaceIdiom == .phone && UIScreen.main.nativeBounds.height == 2436 {
            return true
        }

        return false
    }

    class func saveCookies(response: DataResponse<Any>) {

        if let headerFields = response.response?.allHeaderFields as? [String: String] {
            let url = response.response?.url
            let cookies = HTTPCookie.cookies(withResponseHeaderFields: headerFields, for: url!)
            var cookieArray = [[HTTPCookiePropertyKey: Any]]()
            for cookie in cookies {
                cookieArray.append(cookie.properties!)
            }
            UserDefaults.standard.set(cookieArray, forKey: kSavedCookies)
            UserDefaults.standard.synchronize()
        }
    }

    class func loadCookies() {
        guard let cookieArray = UserDefaults.standard.array(forKey: kSavedCookies) as? [[HTTPCookiePropertyKey: Any]] else { return }
        for cookieProperties in cookieArray {
            if let cookie = HTTPCookie(properties: cookieProperties) {
                HTTPCookieStorage.shared.setCookie(cookie)
            }
        }
    }

    class func removeCookies() {
        let cstorage = HTTPCookieStorage.shared
        
        if let cookies = cstorage.cookies(for: URL(string: kBaseUrl)!) {
            for cookie in cookies {
                cstorage.deleteCookie(cookie)
            }
        }
    }

    class func openDialerWith(number phoneNumber: String) {

        if let url = URL(string: "tel://" + phoneNumber), UIApplication.shared.canOpenURL(url) {

            if #available(iOS 10, *) {
                UIApplication.shared.open(url)

            } else {
                UIApplication.shared.openURL(url)
            }
        }
    }

    class func saveUserDataInDefaults(data: Account) {
        User.shared.id = data.id
        User.shared.userAccountId = data.userAccountId
        User.shared.firstName = data.firstName
        User.shared.lastName = data.lastName
        User.shared.name = data.name
        User.shared.email = data.email
        User.shared.phoneNumber = data.phoneNumber
        User.shared.phoneCode = data.phoneCode
        User.shared.profileImage = data.profileImage
        User.shared.isBlocked = data.isBlocked
        User.shared.isEmailUpdate = data.isEmailUpdate
        User.shared.avgRating = data.avgRating
        User.shared.accountType = data.accountType
        User.shared.referralCode = data.referralCode
        
        UserDefaults.standard.set(data.name, forKey: kUserName)
        UserDefaults.standard.set(data.firstName, forKey: kUserFirstName)
        UserDefaults.standard.set(data.lastName, forKey: kUserLastName)
        UserDefaults.standard.set(data.email, forKey: kUserEmail)
        UserDefaults.standard.set(data.phoneNumber, forKey: kUserMobile)
        UserDefaults.standard.set(data.phoneCode, forKey: kUserMobilecode)
        UserDefaults.standard.set(data.isBlocked, forKey: kUserIsBlocked)
        UserDefaults.standard.set(data.isEmailUpdate, forKey: kUserIsEmailUpdate)
        UserDefaults.standard.set(data.id, forKey: kUserId)
        UserDefaults.standard.set(data.profileImage, forKey: kUserProfileImageUrl)
        
        UserDefaults.standard.set(data.avgRating, forKey: kAvgRating)
        
        UserDefaults.standard.set(data.accountType, forKey: kAccountType)
        UserDefaults.standard.set(data.referralCode, forKey: kReferalCode)
        
    }
    
    class func getUserDataFromDefaults() {
        
        if let name = UserDefaults.standard.value(forKey: kUserName) as? String {
            User.shared.name = name
        }
        
        if let firstName = UserDefaults.standard.value(forKey: kUserFirstName) as? String {
            User.shared.firstName = firstName
        }
        
        if let lastName = UserDefaults.standard.value(forKey: kUserLastName) as? String {
            User.shared.lastName = lastName
        }
        
        if let email = UserDefaults.standard.value(forKey: kUserEmail) as? String {
            User.shared.email = email
        }
        
        if let mobileNumber = UserDefaults.standard.value(forKey: kUserMobile) as? String {
            User.shared.phoneNumber = mobileNumber
        }
        
        if let mobileNumberCode = UserDefaults.standard.value(forKey: kUserMobilecode) as? String {
            User.shared.phoneCode = mobileNumberCode
        }
        
        if let id = UserDefaults.standard.value(forKey: kUserId) as? String {
            User.shared.id = id
        }
        
        if let imageUrl = UserDefaults.standard.value(forKey: kUserProfileImageUrl) as? String {
            User.shared.profileImage = imageUrl
        }
        
        if let isBlocked = UserDefaults.standard.value(forKey: kUserIsBlocked) as? Bool {
            User.shared.isBlocked = isBlocked
        }
        
        if let isEmailUpdate = UserDefaults.standard.value(forKey: kUserIsEmailUpdate) as? Bool {
            User.shared.isEmailUpdate = isEmailUpdate
        }
        
        if let avgRating = UserDefaults.standard.value(forKey: kAvgRating) as? Double {
            User.shared.avgRating = avgRating
        }
        
        if let accountType = UserDefaults.standard.value(forKey: kAccountType) as? Int {
            User.shared.accountType = accountType
        }
        
        if let companyName = UserDefaults.standard.value(forKey: kCompanyName) as? String {
            User.shared.companyName = companyName
        }
        
        if let companyRegistrationNumber = UserDefaults.standard.value(forKey: kCompanyRegistrationNumber) as? String {
            User.shared.companyRegistrationNumber = companyRegistrationNumber
        }
        
        if let referalCode = UserDefaults.standard.value(forKey: kReferalCode) as? String {
            User.shared.referralCode = referalCode
        }
    }

    class func saveLanguageCodeInDefaults(languageCode: String) {
        User.shared.languageCode = languageCode
        User.shared.lastLanguageUpdatedTime = Int(Date().timeIntervalSince1970)
        UserDefaults.standard.set(languageCode, forKey: kLanguageCode)
        UserDefaults.standard.set(User.shared.lastLanguageUpdatedTime, forKey: kLastLanguageUpdatedTime)
    }
    
    
    class func getLanguageCodeDefaults() {
        
        if let languageCode = UserDefaults.standard.value(forKey: kLanguageCode) as? String {
            User.shared.languageCode = languageCode
        }
        
        if let lastLanguageUpdatedTime = UserDefaults.standard.value(forKey: kLastLanguageUpdatedTime) as? Int {
            User.shared.lastLanguageUpdatedTime = lastLanguageUpdatedTime
        }
    }
    
    class func displayMessageInDeviceConsole(message: String) {
        NSLog(message)
    }

    class func formattedDateForMessage() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd MMM, hh:mm a"
        return dateFormatter.string(from: Date())

    }
    
    class func showLazyLoading() -> NVActivityIndicatorView {
        let activityIndicator = NVActivityIndicatorView(frame: CGRect(x: Utility.getScreenWidth()/2 - 15, y: 15, width: 30, height: 30))
        activityIndicator.type = .ballClipRotate
        activityIndicator.color = UIColor.buttonPrimary()
        activityIndicator.tag = 9001
        activityIndicator.startAnimating()
        return activityIndicator
    }
    
    class func showListLoading(viewController: UIViewController, topPadding: CGFloat = 15) {
        let activityIndicator = NVActivityIndicatorView(frame: CGRect(x: Utility.getScreenWidth()/2 - 15, y: topPadding, width: 30, height: 30))
        activityIndicator.type = .ballClipRotate
        activityIndicator.color = UIColor.buttonPrimary()
        activityIndicator.tag = 9001
        activityIndicator.startAnimating()
        viewController.view.addSubview(activityIndicator)
        viewController.view.bringSubviewToFront(activityIndicator)
        viewController.view.setNeedsLayout()
        viewController.view.setNeedsDisplay()
    }
    ///0 - offSet
    class func showLoading(viewController: UIViewController, offSet: CGFloat = 0) {
        let superView = UIView(frame: CGRect(x: 0, y: 0 - offSet, width: Utility.getScreenWidth(), height: Utility.getScreenHeight()))

        //        if let navController = viewController.navigationController, !navController.navigationBar.isTranslucent {
        //            superView.frame =  CGRect(x: 0, y: -64 - offSet, width: Utility.getScreenWidth(), height: Utility.getScreenHeight())
        //        }

        let activityIndicator = NVActivityIndicatorView(frame: CGRect(x: superView.frame.width/2 - 32.5, y: superView.frame.height/2 - 32.5, width: 65, height: 65))
        let iconImageView = UIImageView(frame: CGRect(x: superView.frame.width/2 - 32.5, y: superView.frame.height/2 - 32.5, width: 65, height: 65))

        iconImageView.image =  #imageLiteral(resourceName: "loader")
        superView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        iconImageView.clipsToBounds = true
        iconImageView.layer.cornerRadius = iconImageView.frame.height/2
        superView.tag = 9000
        activityIndicator.type = .circleStrokeSpin
        activityIndicator.color = UIColor.buttonPrimary()
        activityIndicator.startAnimating()
        superView.addSubview(iconImageView)
        superView.addSubview(activityIndicator)
        superView.bringSubviewToFront(activityIndicator)
        superView.bringSubviewToFront(iconImageView)
        //kWindow?.addSubview(superView)
        
        viewController.view.addSubview(superView)
        viewController.view.bringSubviewToFront(superView)
        viewController.view.isUserInteractionEnabled = false
        viewController.view.setNeedsLayout()
        viewController.view.setNeedsDisplay()
    }
    
    class func hideListLoading(viewController: UIViewController?) {
        
        if let activityView = viewController?.view.viewWithTag(9001) {
            activityView.removeFromSuperview()
        }
    }
    
    class func hideLoading(viewController: UIViewController?) {
        //kWindow?.viewWithTag(9000)?.removeFromSuperview()
        
        viewController?.view.isUserInteractionEnabled = true
        viewController?.view.viewWithTag(9000)?.removeFromSuperview()
        /*
        if let activityView = kWindow?.viewWithTag(9000) {
        //viewController?.view.isUserInteractionEnabled = true
            activityView.removeFromSuperview()
        }*/
    }
    
    class func changeStatusBarApperance(bgColor:UIColor = .white, textColor:UIColor = .black){
        if let statusBar = UIApplication.shared.value(forKey: "statusBar") as? UIView {
            statusBar.backgroundColor = UIColor.black
            statusBar.setValue(UIColor.lightGray, forKey: "foregroundColor")
        }
    }
    class func getVisibleViewController(_ rootViewController: UIViewController?) -> UIViewController? {
        var rootVC = rootViewController
        
        if rootVC == nil {
            rootVC = UIApplication.shared.keyWindow?.rootViewController
        }
        
        if rootVC?.presentedViewController == nil {
            
            if let rootViewController = rootVC?.children.last {
                return rootViewController
                
            } else {
                return rootVC
            }
        }
        
        if let presented = rootVC?.presentedViewController {
            if presented.isKind(of: UINavigationController.self) {
                let navigationController = presented as! UINavigationController
                return navigationController.viewControllers.last!
            }
            
            if presented.isKind(of: UITabBarController.self) {
                let tabBarController = presented as! UITabBarController
                return tabBarController.selectedViewController!
            }
            
            return getVisibleViewController(presented)
        }
        return nil
    }

    class func showAlertWithCancel(title: String, message: String, actionTitle: String = "OK", controller: UIViewController, alertAction: ((UIAlertAction) -> Void)? = nil) {
        
        let alert = UIAlertController(title: title,
                                      message: message,
                                      preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.cancel, handler: nil))
        alert.addAction(UIAlertAction(title: actionTitle, style: UIAlertAction.Style.destructive, handler: alertAction))
        controller.present(alert, animated: true, completion: nil)
    }
    
    class func clearUser() {
//        Driver.shared.firstName = ""
//        Driver.shared.lastName = ""
//        Driver.shared.email = ""
//        Driver.shared.mobileNumber = ""
//        Driver.shared.profileImageURL = ""
        
        User.shared.isLoggedIn = false
        User.shared.id = ""
        User.shared.firstName = ""
        User.shared.lastName = ""
        User.shared.name = ""
        User.shared.email = ""
        User.shared.phoneNumber = ""
        User.shared.phoneCode = ""
        User.shared.profileImage = ""
        User.shared.isBlocked = false
        User.shared.isEmailUpdate = false
        User.shared.avgRating = 0.0
        User.shared.accountType = 1
        User.shared.companyName = ""
        User.shared.companyRegistrationNumber = ""
        User.shared.referralCode = ""
        
        UserDefaults.standard.removeObject(forKey: kUserName)
        UserDefaults.standard.removeObject(forKey: kUserFirstName)
        UserDefaults.standard.removeObject(forKey: kUserLastName)
        UserDefaults.standard.removeObject(forKey: kUserEmail)
        UserDefaults.standard.removeObject(forKey: kUserMobile)
        UserDefaults.standard.removeObject(forKey: kUserMobilecode)
        UserDefaults.standard.removeObject(forKey: kUserIsBlocked)
        UserDefaults.standard.removeObject(forKey: kUserIsEmailUpdate)
        UserDefaults.standard.removeObject(forKey: kUserId)
        UserDefaults.standard.removeObject(forKey: kUserProfileImageUrl)
        UserDefaults.standard.removeObject(forKey: kAvgRating)
        
        UserDefaults.standard.removeObject(forKey: kAccountType)
        UserDefaults.standard.removeObject(forKey: kCompanyName)
        UserDefaults.standard.removeObject(forKey: kCompanyRegistrationNumber)
        UserDefaults.standard.removeObject(forKey: kReferalCode)
        UserDefaults.standard.removeObject(forKey: kShouldLoadRejectJobData)
        UserDefaults.standard.removeObject(forKey: kIsUserLoggedIn)
        UserDefaults.standard.removeObject(forKey: kIsGuestUserLoggedIn)
        UserDefaults.standard.removeObject(forKey: kFacilitiesUpdated)
        UserDefaults.standard.removeObject(forKey: kIsCardInfoAdded)
        UserDefaults.standard.removeObject(forKey: kUserId)
        SocketIOManager.sharedInstance.resetSocket()
        Utility.removeCookies()
    }
    

    class func presentImagePicker(viewController: UIViewController) {
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = false
        imagePicker.delegate = viewController as? UIImagePickerControllerDelegate & UINavigationControllerDelegate

        let alert = UIAlertController.init(title: "Select Image", message: "", preferredStyle: UIAlertController.Style.actionSheet)

        let galleryAction = UIAlertAction(title: "Gallery", style: UIAlertAction.Style.default) { (action) in
            imagePicker.sourceType = .photoLibrary
            viewController.present(imagePicker, animated: true, completion: nil)
        }

        let cameraAction = UIAlertAction(title: "Camera", style: UIAlertAction.Style.default) { (action) in
            imagePicker.sourceType = .camera
            viewController.present(imagePicker, animated: true, completion: nil)
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel)

        alert.addAction(galleryAction)
        alert.addAction(cameraAction)
        alert.addAction(cancelAction)

        viewController.present(alert, animated: true, completion: nil)
    }

    class func setupHomeViewController() {
        
        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) == true && SocketIOManager.sharedInstance.socket?.status != SocketIOStatus.connected && !SocketIOManager.sharedInstance.isConnectingSocket {
            SocketIOManager.sharedInstance.establishConnection()
        }
        
        Utility.getUserDataFromDefaults()
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        SocketIOManager.sharedInstance.delegate = appDelegate
        let leftMenuViewController = SideMenuViewController()
        let navController = UINavigationController()///CustomLargeNavigationController()
        navController.setupAppThemeNavigationBar()
        let homeViewController = CategoriesViewController()
        homeViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        navController.viewControllers = [homeViewController]
        SlideMenuOptions.hideStatusBar = false
        SlideMenuOptions.panGesturesEnabled = false
        SlideMenuOptions.contentViewScale = 1.0
        let slideMenuController = SlideMenuController(mainViewController: navController, leftMenuViewController: leftMenuViewController)
        
        if UIApplication.shared.keyWindow != nil {
            UIApplication.shared.keyWindow!.replaceRootViewControllerWith(slideMenuController, animated: true, completion: nil)
            
        } else {
            appDelegate.window?.rootViewController = slideMenuController
            appDelegate.window?.makeKeyAndVisible()
        }
        
        User.shared.isHomeOnceTapped = true
        
        appDelegate.configureTwilio()
    }

    class func setupLoginAsRootViewController() {
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        let navigationController = UINavigationController()///CustomLargeNavigationController()
        navigationController.navigationBar.isTranslucent = false
        navigationController.setupAppThemeNavigationBar()
        let loginSignUpViewController = LoginSignUpViewController()
        navigationController.viewControllers = [loginSignUpViewController]

        
        if UIApplication.shared.keyWindow != nil {
            UIApplication.shared.keyWindow!.replaceRootViewControllerWith(navigationController, animated: true, completion: nil)

        } else {
            appDelegate?.window?.rootViewController = navigationController
            appDelegate?.window?.makeKeyAndVisible()
        }
    }

    class func showSuccess(viewController: UIViewController, labelText: String, completion: @escaping () -> ()) {
        let superView = UIView(frame: CGRect(x: viewController.view.frame.width/2 , y: viewController.view.frame.height/2 , width: 180, height: 150))
        let imageView = UIImageView(frame: CGRect(x: superView.frame.width/2 - 35, y: superView.frame.height/2 - 35 , width: 70, height: 70))

        let label = UILabel(frame: CGRect(x: 0, y: imageView.frame.height + 35 , width: 180, height: 45))

        label.text = labelText
        label.textColor = UIColor.white
        label.textAlignment = .center
        label.numberOfLines = 2
        imageView.image = UIImage(named:"circle_tick")

        superView.center = CGPoint(x: viewController.view.bounds.width/2 , y: viewController.view.bounds.height/2)
        superView.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        superView.layer.cornerRadius = 10
        superView.tag = 8000

        superView.addSubview(imageView)
        superView.bringSubviewToFront(imageView)

        superView.addSubview(label)
        superView.bringSubviewToFront(label)

        viewController.view.addSubview(superView)
        viewController.view.bringSubviewToFront(superView)

        // remove from super view after durations
        let delay = DispatchTime.now() + Double(Int64(3.0 * Float(NSEC_PER_SEC))) / Double(NSEC_PER_SEC)
        DispatchQueue.main.asyncAfter(deadline: delay) {

            if let activityView = viewController.view.viewWithTag(8000) {
                activityView.removeFromSuperview()
                completion()
            }
        }
    }
    
   

    class func addShortcutItems() {
//
//        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) == true {
//            let addAvailability = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.sendItems.rawValue)", localizedTitle: "Send Something Today", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .add), userInfo: nil)
//            let viewEarnings = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.myPacakges.rawValue)", localizedTitle: "View Packages", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .taskCompleted), userInfo: nil)
//            let changeLanguage = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.language.rawValue)", localizedTitle: "Change app Langugage", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .shuffle), userInfo: nil)
//            let help = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.help.rawValue)", localizedTitle: "Contact Us", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .home), userInfo: nil)
//
//            UIApplication.shared.shortcutItems = [changeLanguage, viewEarnings, addAvailability, help]
//
//        } else {
//            let addAvailability = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.sendItems.rawValue)", localizedTitle: "Send Something Today", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .add), userInfo: nil)
//            let changeLanguage = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.language.rawValue)", localizedTitle: "Change app Langugage", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .shuffle), userInfo: nil)
//            let help = UIApplicationShortcutItem(type: "\(Bundle.main.bundleIdentifier ?? "").\(LoggedInLeftMenu.help.rawValue)", localizedTitle: "Contact Us", localizedSubtitle: "", icon: UIApplicationShortcutIcon(type: .home), userInfo: nil)
//
//            UIApplication.shared.shortcutItems = [addAvailability, changeLanguage, help]
//
//        }
    }

    class func animateTableView(tableView: UITableView) {
        tableView.reloadData()
        let cells = tableView.visibleCells
        let tableViewHeight = tableView.bounds.size.height

        for cell in cells {
            cell.transform = CGAffineTransform(translationX: 0, y: tableViewHeight)
        }

        var delayCounter = 0

        for cell in cells {

            UIView.animate(withDuration: 1.20, delay: Double(delayCounter) * 0.05, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: .curveEaseOut, animations: {
                cell.transform = CGAffineTransform.identity
            }, completion: nil)
            delayCounter += 1
        }
    }

    class func animateTableView(animationType: TableViewAnimationType, tableView: UITableView, cell: UITableViewCell) {

        switch animationType {

        case .fromLeft:
            let transform = CATransform3DTranslate(CATransform3DIdentity, -tableView.bounds.size.width, 30, 0)
            cell.layer.transform = transform
            break

        case .fromRight:
            let transform = CATransform3DTranslate(CATransform3DIdentity, tableView.bounds.size.width, 30, 0)
            cell.layer.transform = transform
            break

            //        case 3:
            //            break
            //            let transform = CATransform3DTranslate(CATransform3DIdentity, 0, -tableView.bounds.size.width, 0)
            //            cell.layer.transform = transform
            //            break
        }

        // Animating to final stage
        UIView.animate(withDuration: 1.0) {
            cell.alpha = 1.0
            cell.layer.transform = CATransform3DIdentity
        }
    }

    class func getDistantceBetween(pointA: CLLocationCoordinate2D, pointB: CLLocationCoordinate2D) -> Double {
        let coordinateA = CLLocation(latitude: pointA.latitude, longitude: pointA.longitude)
        let coordinateB = CLLocation(latitude: pointB.latitude, longitude: pointB.longitude)
        return coordinateA.distance(from: coordinateB) // result is in meters
    }

    class func degreesToRadians(degrees: Double) -> Double { return degrees * .pi / 180.0 }
    class func radiansToDegrees(radians: Double) -> Double { return radians * 180.0 / .pi }

    class func findBearingAngle(pointA: CLLocationCoordinate2D, pointB: CLLocationCoordinate2D) -> Double {
        let point1 = CLLocation(latitude: pointA.latitude, longitude: pointA.longitude)
        let point2 = CLLocation(latitude: pointB.latitude, longitude: pointB.longitude)

        let lat1 = Utility.degreesToRadians(degrees: point1.coordinate.latitude)
        let lon1 = Utility.degreesToRadians(degrees: point1.coordinate.longitude)

        let lat2 = Utility.degreesToRadians(degrees: point2.coordinate.latitude)
        let lon2 = Utility.degreesToRadians(degrees: point2.coordinate.longitude)

        let diffBetweenPoints = lon2 - lon1

        let y = sin(diffBetweenPoints) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(diffBetweenPoints)
        let radiansBearing = atan2(y, x)
        let degree = radiansToDegrees(radians: radiansBearing)
        return degree
    }

    /**
     A method that displays in app notifications like push notifications.
     - parameter marker: The marker which we want to animate from one place to other
     - parameter coordinates: The new location to which we want to display our marker on
     */

    class func updateMarker(mapView: GMSMapView, marker:GMSMarker, coordinates: CLLocationCoordinate2D, degree: CLLocationDegrees) {
        // Keep Rotation Short
        print("degree: \(degree)")
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.5)
        marker.rotation = degree
        CATransaction.commit()

        // Movement
        CATransaction.begin()
        CATransaction.setAnimationDuration(2.5)
        marker.position = coordinates

        // Center Map View
        //let camera = GMSCameraUpdate.setTarget(coordinates)
        //mapView.animate(with: camera)
        CATransaction.commit()
    }
    
    class func imageWithImage(image:UIImage, scaledToSize newSize:CGSize) -> UIImage{
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0);
        image.draw(in: CGRect(origin: CGPoint(x: 0,y :0), size: CGSize(width: newSize.width, height: newSize.height)))
        let newImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return newImage
    }
    
    class func drawText(text:NSString, inImage:UIImage) -> UIImage? {
        
        let font = UIFont.systemFont(ofSize: 15)
        let size = inImage.size
        
        //UIGraphicsBeginImageContext(size)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        inImage.draw(in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
        let style : NSMutableParagraphStyle = NSMutableParagraphStyle.default.mutableCopy() as! NSMutableParagraphStyle
        style.alignment = .center
        let attributes:NSDictionary = [ NSAttributedString.Key.font: font, NSAttributedString.Key.paragraphStyle : style, NSAttributedString.Key.foregroundColor : UIColor.white ]
        
        let textSize = text.size(withAttributes: attributes as? [NSAttributedString.Key : Any])
        let rect = CGRect(x: 0, y: 0, width: inImage.size.width, height: inImage.size.height)
        let textRect = CGRect(x: (rect.size.width - textSize.width)/2, y: (rect.size.height - textSize.height)/2 - 4, width: textSize.width, height: textSize.height)
        text.draw(in: textRect.integral, withAttributes: attributes as? [NSAttributedString.Key : Any])
        let resultImage = UIGraphicsGetImageFromCurrentImageContext()
        
        UIGraphicsEndImageContext()
        
        return resultImage
    }
    
    /**
     A method that get coordinates of cuurent location and find address of that location by reverse geoCoding.
     - parameter viewController: The viewController from which method is being called
     */
    
    class func getCurrentLocationAddress(viewController: UIViewController, completionBlock: @escaping ReverseGeoCodeCompletionHandler) {
        Utility.showLoading(viewController: viewController)
        
        //if CLLocationManager.locationServicesEnabled() {
            
          //  switch CLLocationManager.authorizationStatus() {
                
                
            //case .authorizedAlways, .authorizedWhenInUse:
                
                if let location = User.shared.locationManager.location {
                    
                    Utility.reverseGeocodeCoordinate(coordinate: location.coordinate) { (address,state,city,country,error) in
                        Utility.hideLoading(viewController: viewController)
                        
                        if error == nil {
                            completionBlock(address, state, city,country, nil)
                            
                        } else {
                            completionBlock("", "", "","",error)
                        }
                    }
                    
                } else {
                    completionBlock("", "","","",nil)
                    Utility.hideLoading(viewController: viewController)
                }
                
            //case .notDetermined, .restricted, .denied:
              //  locationManager.requestWhenInUseAuthorization()
                //break
                
                
            //}
            
        //}
    }
    
    class func reverseGeocodeCoordinate(coordinate: CLLocationCoordinate2D, completionBlock: @escaping ReverseGeoCodeCompletionHandler) {
        let geocoder = GMSGeocoder()
        
        geocoder.reverseGeocodeCoordinate(coordinate) { response, error in
            
            if let address = response?.firstResult() {
                let lines = address.lines!
                completionBlock(lines.joined(separator: " "), address.administrativeArea ?? "", address.locality ?? "",address.country ?? "",error)
            
            } else {
                
                if let address = response?.results()?.first {
                    let lines = address.lines!
                    completionBlock(lines.joined(separator: " "), address.administrativeArea ?? "", address.subLocality ?? "", address.country ?? "",error)
                    
                } else {
                    completionBlock("", "","","",error)
                }
            }
        }
    }
    
    class func getCountry(handler: @escaping (_ country: String) -> Void) {
        
        if let location = locationManager.location {
            
            CLGeocoder().reverseGeocodeLocation(location, completionHandler: {(placemarks, error) -> Void in
                
                if error != nil { return } else if let country = placemarks?.first?.country, let countryCode = placemarks?.first?.isoCountryCode {
                    print(country)
                    print(countryCode)
                    User.shared.countryCode = countryCode
                    handler(country)
                }
            })
            
        } else {
            handler("")
        }
    }
    
    class func clearPromoCode() {
        UserDefaults.standard.set("", forKey: kPromoCodeApplied)
        User.shared.selectedPromoCode = nil
        let promoData = getPromoCode()
        promoData?.promCode = Mapper<PromoCode>().map(JSONObject: [:])!
        let encodedData = NSKeyedArchiver.archivedData(withRootObject: promoData)
        UserDefaults.standard.set(encodedData, forKey: kPromoCode)
        UserDefaults.standard.synchronize()
    }
    
    class func savePromoCode() {
        
        if let promo = User.shared.selectedPromoCode {
            let promoLocal = PromoLocalModel()
            promoLocal.promCode  = promo
            
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: promoLocal)
            UserDefaults.standard.set(encodedData, forKey: kPromoCode)
            UserDefaults.standard.synchronize()
        }
    }
    
    class func getPromoCode() -> PromoLocalModel? {
        
        if UserDefaults.standard.data(forKey: kPromoCode) != nil {
            let encodedData = UserDefaults.standard.data(forKey: kPromoCode)!
            let data = NSKeyedUnarchiver.unarchiveObject(with: encodedData) as? PromoLocalModel
            
            if data != nil && data?.promCode.id.count ?? 0 > 0 {
                return data
                
            } else {
                return nil
            }
        }
        
        return nil
    }
    
    
    class func pullToRefresh(implementTo controller: UIViewController, AndAddTo tableView: UITableView) {
            let delegate = controller as? RefreshControlDelegate
            let refreshControl = UIRefreshControl()
            refreshControl.tintColor = UIColor.gray
    //        let titleString = NSMutableAttributedString(string: "Refresing...".localized)
    //        titleString.addAttributes([NSAttributedString.Key.foregroundColor : UIColor.titleOrHeadingColor() , .font : UIFont.appThemeFontWithSize(17)], range: NSRange(location: 0, length: titleString.length))
    //        refreshControl.attributedTitle = titleString
            refreshControl.addTarget(controller, action: #selector(delegate?.refreshDataButtonTapped), for: .valueChanged)
            tableView.refreshControl = refreshControl
        }
        
        class func endRefreshing(tableView: UITableView) {
            tableView.refreshControl?.endRefreshing()
        }
        
}
