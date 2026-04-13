//
//  VTConstants.swift
//  passManager
//
//  Created by Umair on 6/19/17.
//  Copyright © 2017 Umair. All rights reserved.
//

import Foundation
import UIKit

enum UploadImageType: String {
    case profileImage
    case GeneralImages
    case identityDocumentsImages
    case preferenceImages
}

enum FarningTimeInterval: Int  {
    case weekly = 0
    case monthly
    case yearly
}

enum VTMessageType: Int {
    case error = 0
    case success
    case info
}

enum Genders: String {
    case MALF = "MALF"
    case FFMALF = "FFMALF"
    case male = "male"
    case female = "female"
}

enum BadgePosition: String {
    case topRight
    case topLeft
    case right
    case left
    case top
    case bottom
    case bottomRight
    case bottomLeft
}

enum JobStatus: Int {
    case noStatus = 0
    case Open
    case Accepted
    case Started
    case Arrived
    case StartJob
    case Completed
    case Finished
    case Rejected
    case Cancelled
}

enum SenderType: Int {
    case user = 1
    case sp = 2
}


enum NotificationType: String, CaseIterable {
    case spOfferAccepted = "spOfferAccepted"
    case spOfferRejected = "spOfferRejected"
    case spOnWay = "spOnWay"
    case spArrived = "spArrived"
    case spStartJob = "spStartJob"
    case spCompleteJob = "spCompleteJob"
    case spCancelJob = "spCancelJob"
    case spResumeJob = "spResumeJob"
    case spPauseJob = "spPauseJob"
    case spLocationTracking = "spLocationTracking"
    case newMessage = "messageSendingToReceiverKey"
    case generalNotifications = "generalNotifications"
    case messageSendingKey = "messageSendingKey"
    case spAddLineItem = "spAddLineItem"
    case spDeleteLineItem = "spDeleteLineItem"
    case spEditLineItem = "spEditLineItem"
    case customNotification = "customNotification"
    case unregisterFromTwilio = "unregisterFromTwilio"
    case adminCompleteJob = "adminCompleteJob"
    case notificationFromAdmin = "notificationFromAdmin"
    case jobTimeOut = "jobTimeOut"
    case spConsultService = "spConsultService"
}

enum SuggestedMoverType: Int {
    case freelancer = 1
    case company
    case companyMover
}

enum FontTypeface : String{
    case bold
    case semiBold
    case medium
    case regular
    case seventSegment
    case systemRegular
}

enum ShortcutItems: String {
    case addAvailability
    case viewEarnings
    case changeLanguage
    case updateTip
    case requestService
    case viewAppointments
}

enum LoggedInLeftMenu: Int {
    case profile = 0
    case home
    case myJobs
    case notifications
    case myProfile
    case wallet
    case payment
    case share
    case promoCode
    case termsConditions
    case privacyPolicy
    case logout
}

enum LoggedGuestInLeftMenu: Int {
    case profile = 0
    case home
    case termsConditions
    case privacyPolicy
    case logout
}

enum LoggedOutLeftMenu: Int {
    case sendItems = 0
    case myPacakges
    case help
    case language
    case login
}

enum TableViewAnimationType: String {
    case fromLeft
    case fromRight
}

let kAppname = "HairLines"
let kGoogleApiKey = "AIzaSyCKxGyZfucl55wk-4CFZo7HBCzPVOeOgJE"
//let kGoogleApiKey = "AIzaSyBRO8-9PkS3p4ZTay5BjR53QJUOQoFvg6M"

let kTermsLink = "https://www.hairlines.app/termsAndConditions.html"
let kPrivicyPolicyLink = "https://www.hairlines.app/privacyPolicy.html"

//var kiOSUserAppUrl = "https://itunes.apple.com/us/app/id1492104588"
//var kAndroidUserAppUrl = "https://play.google.com/store/apps/details?id=apps.harecut.user"

//var kiOSUserAppUrl = "https://itunes.apple.com/us/app/hairlines"
//var kAndroidUserAppUrl = "https://play.google.com/store/apps/details?id=apps.hairlines.user"

var kiOSUserAppUrl = "https://itunes.apple.com/us/app/id1563168738"
var kAndroidUserAppUrl = "https://play.google.com/store/apps/details?id=apps.hairlines.user.barber"

var kUserAppUrl = "http://onelink.to/3ekmja"

// commented to validate URLS of production
//#if Production
//
////let kSocketUrl = "https://api.myharecut.com"
////let kBaseUrl = "https://api.myharecut.com/api/v1/en/"
//
//let kSocketUrl = "http://18.237.180.84:3300"
//let kBaseUrl = "http://18.237.180.84:3300/api/v1/en/"
//
//let kStripeKey = "pk_test_51HIRdrAFQrnBnGI3TmTo44QpdENrFM107sUQPqEhJx7J40eYeblIUt8LV714AOW3bsV4IDgOb9sUFFGDZXj4isTl00Aeo2TVgG"
//let kTwillioBaseURLString = "http://3.137.48.227:6001"
////let kSocketUrl = "https://stagingapi.myharecut.com"
////let kBaseUrl = "https://stagingapi.myharecut.com/api/v1/en/"
////let kStripeKey = "pk_test_hUYB1qfx07I7rJO3rTO4IWGl00It94p6mH"

//#if Staging
//
/////let kSocketUrl = "http://192.168.1.30:3300"
/////let kBaseUrl = "http://192.168.1.30:3300/api/v1/en/"
//
//let kSocketUrl = "https://stagingapi.hairlines.app"
//let kBaseUrl = "https://stagingapi.hairlines.app/api/v1/en/"
//
//let kStripeKey = "pk_test_51HIRdrAFQrnBnGI3TmTo44QpdENrFM107sUQPqEhJx7J40eYeblIUt8LV714AOW3bsV4IDgOb9sUFFGDZXj4isTl00Aeo2TVgG"
//let kTwillioBaseURLString = "http://3.132.196.32:6001"
//
//#else
//// production URLS
/////let kSocketUrl = "http://18.237.180.84:3300"
/////let kBaseUrl = "http://18.237.180.84:3300/api/v1/en/"
//
//let kSocketUrl = "https://api.hairlines.app"
//let kBaseUrl = "https://api.hairlines.app/api/v1/en/"
//
////let kSocketUrl = "https://stagingapi.myharecut.com"
////let kBaseUrl = "https://stagingapi.myharecut.com/api/v1/en/"
//let kStripeKey = "pk_live_51HIRdrAFQrnBnGI3txfyzgfPjfXJaOKO3NZJ2OeF0uYQg2s9AKYU2EpRrU1NkrjkP6s93xPeOAunrqwhUDUHX5gf006xTFYGmc"
//let kTwillioBaseURLString = "http://3.132.196.32:6001" // ignore
//
//#endif

// live URLS
//let kSocketUrl = "https://api.hairlines.app"
//let kBaseUrl = "https://api.hairlines.app/api/v1/en/"
//let kStripeKey = "pk_live_51HIRdrAFQrnBnGI3txfyzgfPjfXJaOKO3NZJ2OeF0uYQg2s9AKYU2EpRrU1NkrjkP6s93xPeOAunrqwhUDUHX5gf006xTFYGmc"


// Staging URLS
let kSocketUrl = "https://stagingapi.hairlines.app/"
let kBaseUrl = "https://stagingapi.hairlines.app/api/v1/en/"
let kStripeKey = "pk_test_51HIRdrAFQrnBnGI3TmTo44QpdENrFM107sUQPqEhJx7J40eYeblIUt8LV714AOW3bsV4IDgOb9sUFFGDZXj4isTl00Aeo2TVgG"

let kTwillioBaseURLString = "http://3.132.196.32:6001" // ignore

let kWindow = (UIApplication.shared.delegate as! AppDelegate).window

let kDeviceToken = "kDeviceToken"
let kIsUserLoggedIn = "kIsUserLoggedIn"
let kIsGuestUserLoggedIn = "kIsGuestUserLoggedIn"
let kIsSPLoggedIn = "kIsSPLoggedIn"
let kRemoveCookies = "kRemoveCookies"
let kFacilitiesUpdated = "kFacilitiesUpdated"

let kLocationUpdate = "locationUpdate"
let kJobAddress = "kJobAddress"
let kShouldLoadRejectJobData = "kShouldLoadRejectJobData"
let kLat = "KLat"
let KLong = "KLong"
let kDuration = "KDuration"
let kDescription = "kDescription"
let kStartTime = "kStartTime"
let kLCAppDidEnterBackground = "kLCAppDidEnterBackground"

let kUserName = "kUserName"
let kUserFirstName = "kUserFirstName"
let kUserLastName = "kUserLastName"
let kUserEmail = "kUserEmail"
let kUserId = "kUserId"
let kUserMobile = "kUserMobile"
let kUserProfileImageUrl = "kUserProfileImageUrl"
let kAvgRating = "kAvgRating"
let kIsCardInfoAdded = "kIsCardInfoAdded"
let kUserMobilecode = "kSMobilecode"
let kUserIsBlocked = "kSPIsBlocked"
let kUserIsEmailUpdate = "kSPIsEmailUpdate"
let kLanguageCode = "kLanguageCode"
let kLastLanguageUpdatedTime = "kLastLanguageUpdatedTime"
let kPackages = "KPackages"
let kSpJobStatuses = ["","  Open  ", "  Accepted  ", "  On The Way  ", "  Arrived  ", "  Started  ", "  Completed  " , "  Rated  " , "  Rejected  ", "  Cancelled  ", "  Time Out  "]

let kAccountType = "kAccountType"
let kCompanyName = "kCompanyName"
let kCompanyRegistrationNumber = "kCompanyRegistrationNumber"
let kReferalCode = "kReferalCode"


// NSNotification

//enum NotificationType: String {
//    case jobOffer = "jobOffer"
//}

let kNewMessagePush = "Your received a message on "
let kOldErrorSessionExpired = "User is not authenticated."
let kErrorSessionExpired = "User is not authorized to visit the api."

let kNoMessageImage = "no_msg"
let kSocketKey = "socket"

let kCornerRadius : CGFloat = 2.0
var kOffSet = 10
let kLocation = "location"
let kSavedCookies = "savedCookies"

// App configurations
let hideLargeTitleForTheWholeApp = false


//S3 Prefix
//let kS3Prefix = "https://rideshare2vote.s3.us-west-2.amazonaws.com/"
let kS3Prefix = "https://hairlines-lives.s3.us-west-2.amazonaws.com/"
let AWSAccesskey = "AKIA5ZEKWCHI45ESOQEZ"
let AWSSecretKey = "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"



let kPromoCode = "kPromoCode"

let kSignupLocationSetting = "kSignupLocationSetting"
let kGetLocationIfNotSet = "kGetLocationIfNotSet"
let kPromoCodeApplied = "kPromoCodeApplied"

let kIsLocationSet = "kIsLocationSet"

