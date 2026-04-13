//
//  MyOrdersViewController.swift
//  RunnahScreens
//
//  Created by Umair Afzal on 17/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import CarbonKit

class MyOrdersViewController: UIViewController {

    // MARK: - Variables & COnstants

    var activeOrderViewController = MyOrdersListingViewController()
    var pastOrdersViewController = MyOrdersListingViewController()

    // MARK: - UIViewController Methods

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // add delay because of large navigation because it should be added after navigation setup
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let items = ["Scheduled".localized,"History".localized]
            let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
            carbonTabSwipeNavigation.setSelectedColor(UIColor.black, font: UIFont.appThemeFontWithSize(20.0))
            carbonTabSwipeNavigation.setNormalColor(UIColor.descriptionTextDark(), font: UIFont.appThemeFontWithSize(20.0))
            carbonTabSwipeNavigation.setTabBarHeight(60.0)
            carbonTabSwipeNavigation.setIndicatorColor(UIColor.buttonPrimary())
            carbonTabSwipeNavigation.toolbar.barTintColor = UIColor.white
            carbonTabSwipeNavigation.toolbar.isTranslucent = false
            carbonTabSwipeNavigation.pageViewController.view.backgroundColor = UIColor.cardColor()
            carbonTabSwipeNavigation.carbonSegmentedControl?.setWidth(Utility.getScreenWidth()/2, forSegmentAt: 0)
            carbonTabSwipeNavigation.carbonSegmentedControl?.setWidth(Utility.getScreenWidth()/2, forSegmentAt: 1)
            carbonTabSwipeNavigation.insert(intoRootViewController: self)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///self.setupLargeNavigationbar(title: "My services", detail: "", icon: nil)
        setUPNavigationbar(title: "My Services".localized, detail: "", viewController: self)
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
}

extension MyOrdersViewController: CarbonTabSwipeNavigationDelegate {

    // MARK: - CarbonTabSwipe Navigation Delegate

    func carbonTabSwipeNavigation(_ viewControllerAtcarbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {

        if index == 0 {
            activeOrderViewController.isPastOrder = false
            return activeOrderViewController
        }
        pastOrdersViewController.isPastOrder = true
        return pastOrdersViewController
    }

    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, didMoveAt index: UInt) {
    }
}
