//
//  SuggestedMoversViewController.swift
//  MovebigUser
//
//  Created by Zeshan on 17/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import CarbonKit
import ObjectMapper

class SuggestedMoversViewController: UIViewController {
    
    // MARK: - Variables & COnstants
    
    var suggestedMoverListViewController = SuggestedMoversListViewController()
    var suggestedCompanyListViewController = SuggestedMoversListViewController()
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    
    let menuButton: UIButton = UIButton (type: UIButton.ButtonType.custom)
    // MARK: - UIViewController Methods
    var jobId = ""
    var notSure = true
    var isFromUserJobDetailVC = false
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // add delay because of large navigation
            let items = ["Freelancers"]
            let carbonTabSwipeNavigation = CarbonTabSwipeNavigation(items: items, delegate: self)
            carbonTabSwipeNavigation.setSelectedColor(UIColor.titlesHeading(), font: UIFont.appThemeBoldFontWithSize(17.0))
            carbonTabSwipeNavigation.setNormalColor(UIColor.descriptionTextLight(), font: UIFont.appThemeBoldFontWithSize(16.0))
            carbonTabSwipeNavigation.setTabBarHeight(0.0)
            carbonTabSwipeNavigation.setIndicatorColor(UIColor.buttonSecondry())
            carbonTabSwipeNavigation.toolbar.barTintColor = UIColor.bgColor()
            carbonTabSwipeNavigation.toolbar.isTranslucent = true
            carbonTabSwipeNavigation.pageViewController.view.backgroundColor = UIColor.bgColor()
            carbonTabSwipeNavigation.carbonSegmentedControl?.setWidth(Utility.getScreenWidth()/2, forSegmentAt: 0)
//            carbonTabSwipeNavigation.carbonSegmentedControl?.setWidth(Utility.getScreenWidth()/2, forSegmentAt: 1)
            carbonTabSwipeNavigation.insert(intoRootViewController: self)
        
        setupNavigationControllerUI()
    }
    

    
    
    
    func setupNavigationControllerUI() {
        
        menuButton.setImage(#imageLiteral(resourceName: "btn_filter"), for: .normal)
        menuButton.addTarget(self, action: #selector(self.menuButtonTapped(button:)), for: UIControl.Event.touchUpInside)
        menuButton.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        let rightBarButton = UIBarButtonItem(customView: menuButton)
        navigationItem.rightBarButtonItem = rightBarButton
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: "Suggested Barbers", detail: "", icon: nil)
        setUPNavigationbar(title: "Suggested Pro".localized, detail: "", viewController: self)
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func backButtonPressed(button: UIButton) {
        if !jobId.isEmpty {
            CreateJob.destroy()
        }
        super.backButtonPressed(button: button)
    }
    
    
    // MARK: - Selectors
    
    @objc func menuButtonTapped(button: UIButton) {
        
        let jobInstructionView = FiltersViewController()
        jobInstructionView.delegate = suggestedMoverListViewController
        jobInstructionView.delegate = suggestedCompanyListViewController
        //jobInstructionView.modalPresentationStyle = .overCurrentContext
        //jobInstructionView.addCustomBackButton(isLargeNavigation: false)
        
        //self.present(jobInstructionView, animated: true, completion: nil)
        self.navigationController?.pushViewController(jobInstructionView, animated: true)
    }
}

extension SuggestedMoversViewController: CarbonTabSwipeNavigationDelegate {
    
    // MARK: - CarbonTabSwipe Navigation Delegate
    
    func carbonTabSwipeNavigation(_ viewControllerAtcarbonTabSwipeNavigation: CarbonTabSwipeNavigation, viewControllerAt index: UInt) -> UIViewController {
        
        if index == 0 {
            suggestedMoverListViewController.moverType = .freelancer
            suggestedMoverListViewController.isFromUserJobDetailVC = isFromUserJobDetailVC
            suggestedMoverListViewController.jobId = jobId
            return suggestedMoverListViewController
        }
        suggestedCompanyListViewController.moverType = .company
        suggestedMoverListViewController.isFromUserJobDetailVC = isFromUserJobDetailVC
        suggestedMoverListViewController.jobId = jobId
        
        return suggestedCompanyListViewController
    }
    
    func carbonTabSwipeNavigation(_ carbonTabSwipeNavigation: CarbonTabSwipeNavigation, didMoveAt index: UInt) {
    }
    
}
