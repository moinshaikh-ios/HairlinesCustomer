//
//  UIViewController+VT.swift
//  Labour Choice
//
//  Created by Umair on 21/06/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import Foundation
import UIKit
import ObjectMapper

extension UIViewController {

    func addCustomBackButton(isLargeNavigation: Bool = false) {
        
        let backButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
        backButton.setImage(#imageLiteral(resourceName: "btn_back"), for: UIControl.State.normal)
        
        backButton.addTarget(self, action: #selector(self.backButtonPressed(button:)), for: UIControl.Event.touchUpInside)
        
        backButton.frame = CGRect(x: 0, y: 0, width: 25, height: 100)
        /*
        if isLargeNavigation, !hideLargeTitleForTheWholeApp {
            backButton.imageEdgeInsets = UIEdgeInsets(top: 15, left: 0, bottom: -15, right: 0)
        }
        */
        if !isLargeNavigation, !hideLargeTitleForTheWholeApp {
            backButton.imageEdgeInsets = UIEdgeInsets(top: 15, left: 0, bottom: -15, right: 0)
        }
        
        let barButton = UIBarButtonItem(customView: backButton)
        let spaceButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
        spaceButton.setTitle("", for: .normal)
        spaceButton.frame = CGRect(x: 25, y: 0, width: 25, height: 100)
        let flexibleSpaceButton = UIBarButtonItem(customView: spaceButton)
        navigationItem.leftBarButtonItems = [barButton]
    }

    func addCustomCrossButton(isLargeNavigation: Bool = false) {
        let crossButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
        crossButton.setImage(#imageLiteral(resourceName: "btn_cancel"), for: UIControl.State.normal)
        
        crossButton.addTarget(self, action: #selector(self.barCancelButtonTapped(button:)), for: UIControl.Event.touchUpInside)
        
        crossButton.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        /*
        if isLargeNavigation {
            crossButton.imageEdgeInsets = UIEdgeInsets(top: 15, left: 0, bottom: -15, right: 0)
        }
        */
        if !isLargeNavigation {
            crossButton.imageEdgeInsets = UIEdgeInsets(top: 15, left: 0, bottom: -15, right: 0)
        }
        let barButton = UIBarButtonItem(customView: crossButton)
        
        navigationItem.leftBarButtonItem = barButton
    }

    @objc func backButtonPressed(button : UIButton) {

        if navigationController != nil {
            navigationController?.popViewController(animated: true)

//            if self.isKind(of: UserInstaBokkContainerViewController.self) {
//                self.dismiss(animated: true, completion: nil)
//            }

        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }

    @objc func barCancelButtonTapped(button: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }

    @objc func backButtonTapped(button: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    func setupLargeNavigationbar(title:String?, detail: String?, icon: UIImage?, imageUrl: String? = nil, rightSpace: CGFloat = 0) {
        
        if let navController = self.navigationController as? CustomLargeNavigationController {
            navController.setUpNavigationBar(title: title, detail: detail, icon: icon, imageUrl: imageUrl, rightSpace: rightSpace)
        }
    }
    
    func setUPNavigationbar(title:String, detail: String, longText: Bool = false, viewController: UIViewController) {
        
        let titleView = OldCategoryTitleView.instanceFromNib()
        if longText {
            titleView.titleLabelText.font = UIFont.appThemeFontWithSize(20)
        } else {
            
        }
        titleView.title = title
        titleView.detail = detail
        titleView.setupTitleView()
        
        viewController.navigationItem.titleView = titleView
    }
    
    func setupLargeNavigationbar(title:String?, detail: String?, icon: UIImage?, imageUrl: String? = nil) {
        
        if let navController = self.navigationController as? CustomLargeNavigationController {
            navController.setUpNavigationBar(title: title, detail: detail, icon: icon, imageUrl: imageUrl)
        }
    }
    //setupLargeNavigationbar(title: "Sign Up", detail: "Tell us a little about yourself",icon: nil)
    
    func removeLargeNavigationBar() {
        
        if let navController = self.navigationController as? CustomLargeNavigationController {
            navController.deleteLargeNavigationBar()
        }
    }

    func topMostViewController() -> UIViewController {
        
        if let sideMenuController = self as? SideMenuViewController {
            
            if sideMenuController.slideMenuController()?.isLeftOpen() ?? false {
                return sideMenuController
            } else {
                
                if let navigation = sideMenuController.slideMenuController()?.mainViewController as? UINavigationController {
                    return navigation.visibleViewController!.topMostViewController()
                }
            }
        }
        
        if let navigation = self as? UINavigationController {
            return navigation.visibleViewController!.topMostViewController()
        }
        
        if let tab = self as? UITabBarController {
            if let selectedTab = tab.selectedViewController {
                return selectedTab.topMostViewController()
            }
            return tab.topMostViewController()
        }
        
        if self.presentedViewController == nil {
            return self
        }
        
        if let navigation = self.presentedViewController as? UINavigationController {
            return navigation.visibleViewController!.topMostViewController()
        }
        
        if let tab = self.presentedViewController as? UITabBarController {
            
            if let selectedTab = tab.selectedViewController {
                return selectedTab.topMostViewController()
            }
            
            return tab.topMostViewController()
        }
        
        return self.presentedViewController!.topMostViewController()
    }
    

    func dismissOnTap() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.dismissViewControllerOnTap))
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
        self.view.isUserInteractionEnabled = true
    }

    @objc func dismissViewControllerOnTap(gesture: UIGestureRecognizer) {
        self.dismiss(animated: true, completion: nil)
    }
}

extension UIViewController: UIGestureRecognizerDelegate {

    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return touch.view == gestureRecognizer.view
    }
}
