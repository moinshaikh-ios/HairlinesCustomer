////
////  SignIn.swift
////  B4 Driver
////
////  Created by Zeshan on 01/10/2018.
////  Copyright © 2018 MobInspire. All rights reserved.
////
//
import Foundation
import ObjectMapper
//
//typealias SignInCompletionHandler = (_ result: SignIn, _ error: NSError?) -> Void
//typealias ImageCompletionHandler = ( _ success: Bool, _ url: String) -> Void
//typealias FacebookGoogleSignUpCompletionHandler = (_ result: Account, _ error: NSError?) -> Void
//
class SignIn: Mappable {

    var token = ""
    var isEmailVerified = false
    var isEmailUpdate = false
    var signUpStepCompleted = 0
    var isSignupCompleted = false
    var userData = Mapper<Account>().map(JSON: [:])!
    var code = ""
    var imageUrl = ""

    required init?(map: Map) {
    }

    func mapping(map: Map) {
        token                          <- map["token"]
        isEmailVerified                <- map["isEmailVerified"]
        signUpStepCompleted            <- map["signUpStepCompleted"]
        isSignupCompleted              <- map["isSignupCompleted"]
        userData                       <- map["account"]
        isEmailUpdate                  <- map["isEmailUpdate"]
        code                           <- map["code"]
        imageUrl                       <- map["data.url"]
    }
//
//    // MARK: - Sign In
//
//    func signIn(viewController: UIViewController, email: String, passsword: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.signIn(withEmail: email, password: passsword) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
////                    Utility.saveDataInDefaults(data: data.spData)
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    // MARK: - Sign Up
//
//    func signUp(viewController: UIViewController, email: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.signUp(withEmail: email) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    UserDefaults.standard.set(data.isSignupCompleted, forKey: "isSignUpCompleted")
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    func isEmailVerified(viewController: UIViewController, token: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.isEmailVerified(withToken: token) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//
//                    if data.isEmailVerified {
//                        Utility.saveUserDataInDefaults(data: data.userData)
//                        completionBlock(data, nil)
//
//                    } else {
//                        //NSError.showErrorWithMessage(message: "Email is not verified yet.", viewController: viewController)
//                        viewController.dismiss(animated: true, completion: nil)
//                    }
//                }
//            }
//        }
//    }
//
//    func updatePersonelInfo(viewController: UIViewController, personalInfo: SignUpData, pickedImage: UIImage, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        uploadImage(viewController: viewController, type: .profileImage, pickedImage: pickedImage) { (success, imageUrl) in
//
//            if success {
//                personalInfo.profileImage = imageUrl
//
//                APIClient.shared.updatePersonalInfo(personalInfo: personalInfo){ (result, error) in
//                    Utility.hideLoading(viewController: viewController)
//
//                    if error != nil {
//                        error?.showErrorBelowNavigation(viewController: viewController)
//                        completionBlock(self, error)
//
//                    } else {
//
//                        if let data = Mapper<SignIn>().map(JSONObject: result) {
//                            completionBlock(data, nil)
//                        }
//                    }
//                }
//
//            } else {
//                Utility.hideLoading(viewController: viewController)
//                NSError.showErrorWithMessage(message: "Error while uploading image.", viewController: viewController)
//            }
//        }
//    }
//
//    func verifyPhoneNumber(viewController: UIViewController, verificationCode: String, phoneCode: String, phoneNumber: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.VerifyPhoneNumber(withVerificationCode: verificationCode, phoneCode: phoneCode, phoneNumber: phoneNumber) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    func resendVerificationCode(viewController: UIViewController, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.resendVerificationCode { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    func uploadImage(viewController: UIViewController, type: UploadImageType, pickedImage: UIImage, completionBlock: @escaping ImageCompletionHandler) {
//
//        APIClient.shared.uploadImage(image: pickedImage, type: type) { (success, imageUrl) in
//
//
//            if success {
//                completionBlock(true,imageUrl)
//
//            } else {
//                completionBlock(false,imageUrl)
//            }
//        }
//    }
//
//
//    // MARK:- FaceBook SignUp
//
//    func verifyFaceBookGoogleToken(Token: String ,viewController: UIViewController, isFacebook:Bool ,completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        if isFacebook {
//
//            APIClient.shared.facebookSignUpLogin(withFacebookToken: Token) {(result, error) in
//                Utility.hideLoading(viewController: viewController)
//
//                if error != nil {
//                    error?.showErrorBelowNavigation(viewController: viewController)
//                    Utility.removeCookies()
//                    completionBlock(self, error)
//
//                } else {
//                    print(result as Any)
//
//                    if let data = Mapper<SignIn>().map(JSONObject: result) {
//                        completionBlock(data, nil)
//                    }
//                }
//            }
//
//        } else {
//
//            APIClient.shared.googleSignUpLogin(withGoogle: Token) {(result, error) in
//                Utility.hideLoading(viewController: viewController)
//
//                if error != nil {
//                    error?.showErrorBelowNavigation(viewController: viewController)
//                    completionBlock(self, error)
//
//                } else {
//                    print(result as Any)
//
//                    if let data = Mapper<SignIn>().map(JSONObject: result) {
//                        completionBlock(data, nil)
//                    }
//                }
//            }
//        }
//    }
//
//    func addFacebookGoogleEmail(email: String, accessToken: String,viaFacebook: Bool ,viewController: UIViewController, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.addFacebookGoogleSignUpEmail(withEmail: email, accessToken: accessToken, viaFacebook: viaFacebook) {(result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//                print(result as Any)
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    func logout(viewController: UIViewController, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.logout { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    // MARK: - Profile
//
//    func fetchProfile(viewController: UIViewController, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.fetchProfile { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//
//    func updateProfile(viewController: UIViewController, firstName: String, lastName: String, pickedImage: UIImage, phoneCode: String, phoneNumber: String, companyName: String, companyRegistrationNumber: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        uploadImage(viewController: viewController, type: .profileImage, pickedImage: pickedImage) { (success, imageUrl) in
//
//            if success {
//
//                APIClient.shared.updateProfile(withFirstName: firstName, lastName: lastName, profileImage: imageUrl, phoneCode: phoneCode, phoneNumber: phoneNumber, companyName: companyName, companyRegistrationNumber: companyRegistrationNumber) { (result, error) in
//                    Utility.hideLoading(viewController: viewController)
//
//                    if error != nil {
//                        error?.showErrorBelowNavigation(viewController: viewController)
//                        completionBlock(self, error)
//
//                    } else {
//
//                        if let data = Mapper<SignIn>().map(JSONObject: result) {
//                            completionBlock(data, nil)
//                        }
//                    }
//                }
//
//            } else {
//                Utility.hideLoading(viewController: viewController)
//                NSError.showErrorWithMessage(message: "Error while uploading image.", viewController: viewController)
//            }
//        }
//    }
//
//    func changePassword(viewController: UIViewController, currentPassword: String, password: String, completionBlock: @escaping SignInCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//
//        APIClient.shared.changePassword(withCurrentPassword: currentPassword, password: password) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//
//            } else {
//
//                if let data = Mapper<SignIn>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
}

class Account: Mappable {

    var id = ""
    var userAccountId = ""
    var firstName = ""
    var lastName = ""
    var name = ""
    var profileImage = ""
    var userType = ""
    var isBlocked = false
    var email = ""
    var isEmailUpdate = false
    var phoneCode = ""
    var phoneNumber = ""
    var resetPhoneNumberCode = ""
    var resetPhoneNumber = ""
    var avgRating: Double = 0.0
    var jobsDoneCount = 0
    var accountType: Int = 0
    var referralCode = ""
    var isVerifiedByAdmin = false
    var isSignUpCompleted = false
    var stepCompleted = 0
    var isPhoneNumberRequired = false

    required init?(map: Map) {
    }

    func mapping(map: Map) {
        id                          <- map["_id"]
        userAccountId               <- map["userAccountId"]
        firstName                   <- map["firstName"]
        lastName                    <- map["lastName"]
        name                        <- map["name"]
        profileImage                <- map["profileImage"]
        userType                    <- map["userType"]
        isBlocked                   <- map["isBlocked"]
        email                       <- map["email"]
        isEmailUpdate               <- map["isEmailUpdate"]
        phoneCode                   <- map["phonePreFix"]
        phoneNumber                 <- map["phoneNumber"]
        resetPhoneNumberCode        <- map["resetPhoneNumberPrefix"]
        resetPhoneNumber            <- map["resetPhoneNumber"]
        avgRating                   <- map["avgRating"]
        jobsDoneCount               <- map["jobsDoneCount"]
        accountType                 <- map["type"]
        isSignUpCompleted           <- map["isSignUpCompleted"]
        stepCompleted               <- map["stepCompleted"]
        referralCode                <- map["referralCode"]
        isPhoneNumberRequired       <- map["isPhoneNumberRequired"]
        //print(isPhoneNumberRequired)
    }
    
}
//
//    // MARK:- Google SignUp
//
//
//}

class VerificationCode: Mappable {
    
    var code = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        code                          <- map["verificationCode"]
        
    }
    
}


class TemporaryPassword: Mappable {
    
    var password = ""
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        password                          <- map["password"]
        
    }
    
}

class Wallet: Mappable {
    
    var money: Double = 0.0
    
    required init?(map: Map) {
    }
    
    func mapping(map: Map) {
        money                          <- map["walletAmount"]
        
    }
    
}
