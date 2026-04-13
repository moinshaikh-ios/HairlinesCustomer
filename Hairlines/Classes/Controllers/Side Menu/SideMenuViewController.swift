//
//  SideMenuViewController.swift
//  Boon4
//
//  Created by Mac on 19/09/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import ObjectMapper
import AWSS3

class SideMenuViewController: UIViewController {
    
    var loggedInItems = ["Book a Service".localized,
                         "My Services".localized,
                         "Notifications".localized,
                         "Manage Account".localized,
                         "Wallet".localized,
                         "Payment".localized,
                         "Invite Friend(s)".localized,
                         "Promo Code".localized,
                         "Contact Support".localized,
                         "Terms & Conditions".localized,
                         "Logout".localized]
    
    var loggedInImages = [#imageLiteral(resourceName: "icon_home"), #imageLiteral(resourceName: "icon_my_packages"), #imageLiteral(resourceName: "icon_notifications"), #imageLiteral(resourceName: "icon_my_profile"), #imageLiteral(resourceName: "icon_wallet"), #imageLiteral(resourceName: "icon_payment"), #imageLiteral(resourceName: "invite_friends"),#imageLiteral(resourceName: "icon_share"), #imageLiteral(resourceName: "ico_contact_support"), #imageLiteral(resourceName: "icon_help"), #imageLiteral(resourceName: "icon_logout")]
    
    let homeNavigationController = UINavigationController()///CustomLargeNavigationController()
    let myJobsNavigationController = UINavigationController()///CustomLargeNavigationController()
    let notificationNavigationController = UINavigationController()///CustomLargeNavigationController()
    let profileNavigationController = UINavigationController()///CustomLargeNavigationController()
    let paymentNavigationController = UINavigationController()///CustomLargeNavigationController()
    let shareNavigationController = UINavigationController()///CustomLargeNavigationController()
    let promoCodeNavigationController = UINavigationController()///CustomLargeNavigationController()
    let contactSupportNavigationController = UINavigationController()///CustomLargeNavigationController()
    let termsNavigationController = UINavigationController()///CustomLargeNavigationController()
    let facilitiesNavigationController = UINavigationController()///CustomLargeNavigationController()
    
    let categoriesViewController = CategoriesViewController()
    let myOrdersViewController = MyOrdersViewController()
    let notificationsViewController = NotificationsViewController()
    let myProfileViewController = MyProfileViewController()
    let paymentVieController = PaymentsViewController()
    let shareviewController = ShareRaferralViewController()
    let promoCodeViewController = PromoCodesViewController()
    let contactSupportViewController = ContactSupportViewController()
    let termsviewController = WebViewController()
    
    let facilitiesViewController = WalletViewController()
    
    @IBOutlet weak var driveWithUsButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    var badgeInfo = Mapper<BadgeCount>().map(JSONObject: [:])!
    
    var termsDescription = ""
    
    var isGuestUser: Bool {
        return UserDefaults.standard.bool(forKey: kIsGuestUserLoggedIn)
    }
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadData()
        setupViewControllerUI()
        
        if isGuestUser {
            loggedInItems = ["Home".localized, "Terms of Use".localized, "Privacy Policy".localized , "Logout".localized]
            loggedInImages = [#imageLiteral(resourceName: "icon_home"), #imageLiteral(resourceName: "icon_help"), #imageLiteral(resourceName: "icon_help"), #imageLiteral(resourceName: "icon_logout")]
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        badgeInfo.getBadgeCount { (result, error) in
            
            if error == nil {
                self.tableView.reloadData()
            }
        }
        
        APIClient.shared.getTermsConditionUpdate({ (res, err) in
            
            if err != nil {
                
            } else {
                
                if let termsData = Mapper<TermsCondition>().map(JSONObject: res) {
                    self.termsDescription = termsData.termAndConditionDescription
                }
            }
        })
        
        loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        tableView.reloadData()
    }
    
    // MARK: - UIViewController Helper Methods
    
    func setupViewControllerUI() {
        termsviewController.isTermsPolicy = true
        facilitiesViewController.isFromSideMenu = true
        
        categoriesViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        myOrdersViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        notificationsViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        myProfileViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        paymentVieController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        shareviewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        promoCodeViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        contactSupportViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        termsviewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        facilitiesViewController.addLeftBarButtonWithImage(#imageLiteral(resourceName: "btn_menu"))
        
        homeNavigationController.setupAppThemeNavigationBar()
        myJobsNavigationController.setupAppThemeNavigationBar()
        notificationNavigationController.setupAppThemeNavigationBar()
        profileNavigationController.setupAppThemeNavigationBar()
        paymentNavigationController.setupAppThemeNavigationBar()
        shareNavigationController.setupAppThemeNavigationBar()
        promoCodeNavigationController.setupAppThemeNavigationBar()
        contactSupportNavigationController.setupAppThemeNavigationBar()
        termsNavigationController.setupAppThemeNavigationBar()
        facilitiesNavigationController.setupAppThemeNavigationBar()
        
        homeNavigationController.viewControllers = [categoriesViewController]
        myJobsNavigationController.viewControllers = [myOrdersViewController]
        notificationNavigationController.viewControllers = [notificationsViewController]
        profileNavigationController.viewControllers = [myProfileViewController]
        paymentNavigationController.viewControllers = [paymentVieController]
        shareNavigationController.viewControllers = [shareviewController]
        promoCodeNavigationController.viewControllers = [promoCodeViewController]
        contactSupportNavigationController.viewControllers = [contactSupportViewController]
        termsNavigationController.viewControllers = [termsviewController]
        facilitiesNavigationController.viewControllers = [facilitiesViewController]
    }
    
    // MARK: - Private Methods
    
    
    func changeViewController(_ menu: LoggedInLeftMenu) {
        
        switch menu {
            
        case .profile:
            self.slideMenuController()?.changeMainViewController(profileNavigationController, close: true)
            break
            
        case .home:
            self.slideMenuController()?.changeMainViewController(homeNavigationController, close: true)
            
        case .myJobs:
            myJobsNavigationController.popToRootViewController(animated: false)
            self.slideMenuController()?.changeMainViewController(myJobsNavigationController, close: true)
            
        case .notifications:
            self.slideMenuController()?.changeMainViewController(notificationNavigationController, close: true)
            
        case .myProfile:
            self.slideMenuController()?.changeMainViewController(profileNavigationController, close: true)
        case .wallet:
            self.slideMenuController()?.changeMainViewController(facilitiesNavigationController, close: true)
        case .payment:
            self.slideMenuController()?.changeMainViewController(paymentNavigationController, close: true)
            break
        case .share:
            self.slideMenuController()?.changeMainViewController(shareNavigationController, close: true)
            break
        case .promoCode:
            self.slideMenuController()?.changeMainViewController(promoCodeNavigationController, close: true)
            break
            
        case .termsConditions:
            //termsviewController.link = kTermsLink
            //termsviewController.titleText  = loggedInItems[menu.rawValue - 1]
            termsviewController.htmlString = termsDescription
            self.slideMenuController()?.changeMainViewController(contactSupportNavigationController, close: true)
            break
        case .privacyPolicy:
            termsviewController.isTermsPolicy = false
            termsviewController.htmlString = termsDescription
            termsviewController.link = kTermsLink//kPrivicyPolicyLink
            termsviewController.titleText  = loggedInItems[menu.rawValue - 1]
            self.slideMenuController()?.changeMainViewController(termsNavigationController, close: true)
            break
        
            
        default:
            
            let logoutViewController = LogoutViewController()
            logoutViewController.delegate = self
            logoutViewController.modalPresentationStyle = .overCurrentContext
            self.present(logoutViewController, animated: true, completion: nil)
            break
        }
    }
    
    func guestChangeViewController(_ menu: LoggedGuestInLeftMenu) {
        
        switch menu {
            
        case .profile:
            self.slideMenuController()?.changeMainViewController(profileNavigationController, close: true)
            break
        case .home:
            self.slideMenuController()?.changeMainViewController(homeNavigationController, close: true)
        case .termsConditions:
            termsviewController.link = kTermsLink
            termsviewController.titleText  = loggedInItems[menu.rawValue - 1]
            self.slideMenuController()?.changeMainViewController(termsNavigationController, close: true)
            break
        case .privacyPolicy:
            termsviewController.isTermsPolicy = false
            termsviewController.link = kTermsLink//kPrivicyPolicyLink
            termsviewController.titleText  = loggedInItems[menu.rawValue - 1]
            self.slideMenuController()?.changeMainViewController(termsNavigationController, close: true)
            break
        default:
            logOut()
            break
        }
    }
    
    // MARK: - IBActions
    
    @IBAction func driveWithUsButtonTapped(_ sender: Any) {
        let appStoreLink = User.shared.iosRiderAppUrl
        if let url = URL(string: appStoreLink), UIApplication.shared.canOpenURL(url) {
            // Attempt to open the URL.
            UIApplication.shared.open(url, options: [:], completionHandler: {(success: Bool) in
                if success {
                    print("Launching \(url) was successful")
                }})
        }
    }
    
    // MARK: - Private Methods
    
    
    
    
    func loadData() {
        
        if !User.shared.isLoggedIn {
            return
        }
        
        APIClient.shared.getUserProfile() { (result, error) in

            if error == nil {

                if let data = Mapper<Account>().map(JSONObject: result) {
                    Utility.saveUserDataInDefaults(data: data)
                    self.tableView.reloadData()
                }
            }
        }
    }

    
    
    func logOut() {
        //Utility.showLoading(viewController: self)
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.logOut()
    }
}

extension SideMenuViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UITableView DataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return loggedInItems.count + 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.row ==  0 {
            let cell = SideMenuTopTableViewCell.cellForTableView(tableView: tableView)
            
            cell.nameLabel.text = User.shared.firstName + " " +  User.shared.lastName
            
            cell.ratingLabel.text = String(format: "%.2f", User.shared.avgRating)
            cell.ratingView.settings.fillMode = .precise
            cell.ratingView.rating = User.shared.avgRating
            
            let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: User.shared.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
            
            if let url = URL(string: secturedURL) {
                cell.profileImageView.af_setImage(withURL: url)
            }
            cell.profileImageView.layer.cornerRadius = 30
            cell.profileImageView.layer.masksToBounds = true
            return cell
        }
        
        let cell = SideMenuTableViewCell.cellForTableView(tableView: tableView)
        cell.NameLabel.text = loggedInItems[indexPath.row-1]
        cell.leftImageView.image = loggedInImages[indexPath.row-1]
        
        if indexPath.row == 3 {
            
            if User.shared.notificationBadge > 0, User.shared.isLoggedIn, !isGuestUser {
                cell.notifiationView.isHidden = false
                cell.badgeLabel.text = "\(User.shared.notificationBadge)"
                
            } else {
                cell.notifiationView.isHidden = true
            }
            
        } else {
            cell.notifiationView.isHidden = true
        }
        
        // Logout
        if indexPath.row == loggedInItems.count {
            cell.NameLabel.font = UIFont.appThemeFontWithSize(16)
            cell.NameLabel.textColor = #colorLiteral(red: 0.1960784314, green: 0.1921568627, blue: 0.2117647059, alpha: 1)
        } else {
            cell.NameLabel.font = UIFont.appThemeFontWithSize(16)
            cell.NameLabel.textColor = .black
        }
        
        if isGuestUser, indexPath.row == loggedInItems.count {
            // new cell
            let cell = SideMenuGuestButtonTableViewCell.cellForTableView(tableView: tableView)
            
            return cell
        }
        
        return cell
    }
    
    // MARK: - UITableView Delegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if isGuestUser, let menu = LoggedGuestInLeftMenu(rawValue: indexPath.row) {
            self.guestChangeViewController(menu)
        } else if let menu = LoggedInLeftMenu(rawValue: indexPath.row) {
            self.changeViewController(menu)
        }
    }
}

extension SideMenuViewController: LogoutDelegate {
    func didTappedOkButton() {
        logOut()
    }
    
    
}
