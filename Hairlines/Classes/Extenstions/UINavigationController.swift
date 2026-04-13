//
//  UINavigationController+VT.swift
//  Labour Choice
//
//  Created by Umair on 6/19/17.
//  Copyright © 2017 Umair. All rights reserved.
//

import Foundation
import UIKit

@objc protocol BarButtonHandler {
    @objc optional func rightBarButton(sender: UIButton)
    @objc optional func leftBarButton(sender: UIButton)
}

enum BarButtonDirection: String {
    case right
    case left
}

extension UINavigationController {

    func transparentNavigationBar() {
        self.navigationBar.setBackgroundImage(UIImage(), for: .default)
        self.navigationBar.shadowImage = UIImage()
        self.navigationBar.isTranslucent = true
        self.navigationBar.barTintColor = UIColor.clear
        self.navigationBar.backgroundColor = .clear
    }

    func setupHomeNavigationBar() {
        self.navigationBar.setBackgroundImage(UIImage(), for: UIBarMetrics.default)
        self.navigationBar.shadowImage = UIImage()
        navigationBar.tintColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        self.navigationBar.isTranslucent = false
    }

    func setAttributedTitle() {
        let attributes = [NSAttributedString.Key.font: UIFont.appThemeFontWithSize(19.0), NSAttributedString.Key.foregroundColor: UIColor.white] //change size as per your need here.
        self.navigationBar.titleTextAttributes = attributes
    }

    func nonTransparentNavigationBar() {
        self.navigationBar.setBackgroundImage(UIImage(color: #colorLiteral(red: 0.9996390939, green: 1, blue: 0.9997561574, alpha: 1)), for: .default)
        self.navigationBar.shadowImage = UIImage()
        self.navigationBar.isTranslucent = false
        self.navigationBar.barTintColor = .black
        self.navigationBar.backgroundColor = #colorLiteral(red: 0.9996390939, green: 1, blue: 0.9997561574, alpha: 1)
    }

    func setupAppThemeNavigationBar() {
        
        
        if #available(iOS 13.0, *) {
            
            let navBarAppearance = UINavigationBarAppearance()
            navBarAppearance.configureWithDefaultBackground()
            navBarAppearance.backgroundColor = UIColor.white
            navBarAppearance.shadowColor = UIColor.clear
            navBarAppearance.shadowImage = UIImage()
            let buttonAppearance = UIBarButtonItemAppearance()
            buttonAppearance.normal.titleTextAttributes = [NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1) , NSAttributedString.Key.font: UIFont.appThemeFontWithSize(17.0)]
            navBarAppearance.buttonAppearance = buttonAppearance
            navigationBar.barTintColor = #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)
            navigationBar.tintColor = UIColor.titlesHeading()
            navigationBar.isTranslucent = false
            navigationBar.standardAppearance = navBarAppearance
            navigationBar.scrollEdgeAppearance = navBarAppearance
            navigationBar.compactAppearance = navBarAppearance
            
        } else {
            
            navigationBar.setBackgroundImage(nil, for: .default)
            navigationBar.shadowImage = UIImage()
            navigationBar.barTintColor = #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)
            navigationBar.tintColor = UIColor.titlesHeading()
            navigationBar.isTranslucent = false
            navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1) , NSAttributedString.Key.font: UIFont.appThemeFontWithSize(17.0)]
            navigationBar.layer.shadowColor = UIColor.black.cgColor
            navigationBar.layer.shadowOffset = CGSize(width: 0.0, height: 2.0)
            navigationBar.layer.shadowRadius = 3
            navigationBar.layer.shadowOpacity = 0.16
            navigationBar.layer.masksToBounds = false
            navigationBar.layer.backgroundColor = UIColor.white.cgColor
            navigationBar.layer.borderColor = UIColor.clear.cgColor
            
        }
    }
    
    @discardableResult
    func popTo(viewController: AnyClass) -> Bool {
        
        for controller in self.viewControllers as Array {
            
            if controller.isKind(of: viewController) {
                self.popToViewController(controller, animated: true)
                return true
            }
        }
        
        return false
    }
    
    func addCustomBarButton(controller: UIViewController, title: String = "Save", image: UIImage?, direction: BarButtonDirection = .right, isLargeNavigation: Bool = false) {
        let delegate = controller as? BarButtonHandler
        let saveButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
        saveButton.titleLabel?.font = UIFont.appThemeFontWithSize(16)
        
        if image != nil {
            saveButton.setImage(image, for: .normal)
            
        } else {
            saveButton.setTitle(title, for: .normal)
        }
        
        saveButton.setTitleColor(UIColor.buttonPrimary(), for: .normal)
        saveButton.frame = CGRect(x: 0, y: 0, width: 34, height: 34)
        
        if isLargeNavigation {
            saveButton.imageEdgeInsets = UIEdgeInsets(top: 12, left: 0, bottom: -12, right: 0)
        }
        let barButton = UIBarButtonItem(customView: saveButton)
        
        if direction == .right {
            saveButton.addTarget(controller, action: #selector(delegate?.rightBarButton(sender:)), for: UIControl.Event.touchUpInside)
            controller.navigationItem.rightBarButtonItem = barButton
            
        } else {
            saveButton.addTarget(controller, action: #selector(delegate?.leftBarButton(sender:)), for: UIControl.Event.touchUpInside)
            controller.navigationItem.leftBarButtonItem = barButton
        }
    }
    
    func addCustomBarButtons(controller: UIViewController, titles: [String] = ["Save"], images: [UIImage]?, direction: BarButtonDirection = .right, isLargeNavigation: Bool = false) {
        let delegate = controller as? BarButtonHandler
        var buttons = [UIButton]()
        var barButtonItems = [UIBarButtonItem]()
        var isImage = false
        
        if images != nil {
            isImage = true
            
        } else {
            isImage = false
        }
        
        for i in 0..<(isImage ? images!.count : titles.count) {
            buttons.append(UIButton (type: UIButton.ButtonType.custom))
            buttons[i].titleLabel?.font = UIFont.appThemeFontWithSize(16)
            buttons[i].tag = i
            buttons[i].setTitleColor(UIColor.buttonPrimary(), for: .normal)
            buttons[i].frame = CGRect(x: 0, y: 0, width: 24, height: 24)
            
            if isImage {
                buttons[i].setImage(images?[i], for: .normal)
                
            } else {
                buttons[i].setTitle(titles[i], for: .normal)
            }
            
            if isLargeNavigation {
                buttons[i].imageEdgeInsets = UIEdgeInsets(top: 15, left: 0, bottom: -15, right: 0)
            }
            barButtonItems.append(UIBarButtonItem(customView: buttons[i]))
            
            if direction == .right {
                buttons[i].addTarget(controller, action: #selector(delegate?.rightBarButton(sender:)), for: UIControl.Event.touchUpInside)
                
            } else {
                buttons[i].addTarget(controller, action: #selector(delegate?.leftBarButton(sender:)), for: UIControl.Event.touchUpInside)
            }
        }
        if direction == .right {
            controller.navigationItem.rightBarButtonItems = barButtonItems
            
        } else {
            controller.navigationItem.leftBarButtonItems = barButtonItems
        }
    }
}
