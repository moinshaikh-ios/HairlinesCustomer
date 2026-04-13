//
//  SuccessfullPopupViewController.swift
//  Boon4
//
//  Created by Huzaifa on 9/19/18.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit

//protocol SuccessfullPopupViewControllerDelegate {
//    func didTappedContinueButton(viewController: SuccessfullPopupViewController)
//}

protocol FilterAppliedViewControllerDelegate {
    func didFilterApplied()
}


class FiltersViewController: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var backgroundView: UIView!
    
    @IBOutlet weak var applyButton: TradesMenButton!
    @IBOutlet weak var clearAllButton: TradesMenButton!
    
    
    @IBOutlet weak var tableView: UITableView!
    
    var subServiceTableViewCell = SubServiceTableViewCell.instanceFromNib()
    var distanceTableViewCell = DistanceTableViewCell.instanceFromNib()
    var ratingTableViewCell = RatingTableViewCell.instanceFromNib()
    var isFirstTimeLoad = false
    var instructions = ""
    var delegate : FilterAppliedViewControllerDelegate?
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        backgroundView.roundCorner(uiViewCorner: .bottomLeft, radius: 4.0)
        backgroundView.roundCorner(uiViewCorner: .topLeft, radius: 4.0)
        clearAllButton.setTitleColor(UIColor.buttonPrimary(), for: .normal)
        clearAllButton.backgroundColor = UIColor.bgColor()
        clearAllButton.borderColor = UIColor.buttonPrimary()
        clearAllButton.borderWidth = 1
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.isNavigationBarHidden = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.isNavigationBarHidden = false
    }
    
    
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
        
        tableView.delegate = self
        tableView.dataSource = self
        
        
        if CreateJob.shared().barberGender == 1 {
            subServiceTableViewCell.titleLabel.text = "Male"
            selectedField()
        } else if CreateJob.shared().barberGender == 2 {
            subServiceTableViewCell.titleLabel.text = "Female"
            selectedField()
        } else if CreateJob.shared().barberGender == 0 {
            subServiceTableViewCell.titleLabel.text = "Both"
            selectedField()
        }
        
        
    }
    
    func selectedField() {
        subServiceTableViewCell.titleView.backgroundColor = UIColor.buttonPrimary()
        subServiceTableViewCell.titleLabel.textColor = UIColor.bgColor()
        subServiceTableViewCell.titleView.borderColor = UIColor.buttonPrimary()
        subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
    }
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    
    @objc func genderSelectionButtonTapped (_ sender: UIButton) {
        
        if subServiceTableViewCell.toggleSectionbutton.currentImage == #imageLiteral(resourceName: "arrow_down copy") {
            subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_up copy"), for: .normal)
            isFirstTimeLoad = true
        } else {
            subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
            isFirstTimeLoad = false
        }
        
        
        tableView.reloadData()
    }
    
    
    @objc func maleFemaleSelectionButtonTapped (_ sender: UIButton) {
        
        if sender.tag == 1 {
            subServiceTableViewCell.titleLabel.text = "Male"
            CreateJob.shared().barberGender = 1
        } else if sender.tag == 2 {
            subServiceTableViewCell.titleLabel.text = "Female"
            CreateJob.shared().barberGender = 2
        } else {
            subServiceTableViewCell.titleLabel.text = "Both"
            CreateJob.shared().barberGender = 0
        }
        
        selectedField()
        isFirstTimeLoad = false
        tableView.reloadData()
    }
    
    @IBAction func applyButtonTapped(_ sender: Any) {
        
        if subServiceTableViewCell.titleLabel.text == "Select Gender" {
            NSError.showErrorWithMessage(message: "Please select gender to proceed.".localized, viewController: self)
            return
        } else {
            
            CreateJob.shared().isFilterApplied = true
            delegate?.didFilterApplied()
            //NotificationCenter.default.post(name: Notification.Name(rawValue: "filterApplied"), object: nil)
            if let navController = self.navigationController {
                navController.popViewController(animated: true)
            }
            //dismiss(animated: true, completion: nil)
        }
        
    }
    @IBAction func clearAllButtonTapped(_ sender: Any) {
        
        
        CreateJob.shared().isFilterApplied = false
        
        subServiceTableViewCell.titleLabel.text = "Select Gender"
        subServiceTableViewCell.titleView.backgroundColor = UIColor.bgColor()
        subServiceTableViewCell.titleLabel.textColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        subServiceTableViewCell.titleView.borderColor = #colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 1)
            subServiceTableViewCell.titleView.borderWidth = 1
        subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
        isFirstTimeLoad = false
        
        ratingTableViewCell.rangeSliderSlider.minimumValue = 0.5
        ratingTableViewCell.rangeSliderSlider.maximumValue = 5
        distanceTableViewCell.distanceSlider.value = 0
        distanceTableViewCell.distanceLabel.text = "0 Mi"
        resetFilters()
        tableView.reloadData()
        
        //delegate?.didFilterApplied()
        if let navController = self.navigationController {
            navController.popViewController(animated: true)
        }
    }
    func resetFilters() {
        CreateJob.shared().barberGender = -1
        CreateJob.shared().isFilterApplied = false
        CreateJob.shared().minRating = 0.0
        CreateJob.shared().maxRating = 5.0
        CreateJob.shared().distance = 0
    }
    
    @IBAction func crossButtonTapped(_ sender: Any) {
        
        
        if let navController = self.navigationController {
            navController.popViewController(animated: true)
        }
        //dismiss(animated: true, completion: nil)
        
    }
    
    // MARK: - Private Methods

}

extension FiltersViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch indexPath.row {
        case 0:
            //var cell = tableView.register(SubServiceTableViewCell.self, indexPath: indexPath)
            
            //cell.selectServiceButton.tag = indexPath.section
            //cell.selectServiceButton.accessibilityValue = "\(indexPath.row)"
            
            subServiceTableViewCell.selectionStyle = .none
            subServiceTableViewCell.maleButton.tag = 1
            subServiceTableViewCell.femaleButton.tag = 2
            subServiceTableViewCell.bothButton.tag = 3
            
            subServiceTableViewCell.maleButton.accessibilityValue = "\(indexPath.row)"
            subServiceTableViewCell.femaleButton.accessibilityValue = "\(indexPath.row)"
            subServiceTableViewCell.bothButton.accessibilityValue = "\(indexPath.row)"
            
            if !isFirstTimeLoad {
                subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
                subServiceTableViewCell.maleButtonView.isHidden = true
                subServiceTableViewCell.femaleButtonView.isHidden = true
                subServiceTableViewCell.bothButtonView.isHidden = true
            } else {
                subServiceTableViewCell.maleButtonView.isHidden = false
                subServiceTableViewCell.femaleButtonView.isHidden = false
                subServiceTableViewCell.bothButtonView.isHidden = false
            }
            
            subServiceTableViewCell.maleButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped), for: .touchUpInside)
            subServiceTableViewCell.femaleButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped), for: .touchUpInside)
            subServiceTableViewCell.bothButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped(_:)), for: .touchUpInside)
            
            subServiceTableViewCell.toggleSectionbutton.addTarget(self, action: #selector(genderSelectionButtonTapped), for: .touchUpInside)
            
            return subServiceTableViewCell

        case 1:
            ratingTableViewCell.ageRangeLabel.text = "\(CreateJob.shared().minRating).\(CreateJob.shared().maxRating)"
            ratingTableViewCell.rangeSliderSlider.valueLabelPosition = .top
            ratingTableViewCell.rangeSliderSlider.value = [CGFloat(CreateJob.shared().minRating), CGFloat(CreateJob.shared().maxRating)]
            
            //ratingTableViewCell.rangeSliderSlider.minimumValue = CGFloat(CreateJob.shared().maxRating)
            return ratingTableViewCell
        case 2:
            distanceTableViewCell.distanceLabel.text = "\(CreateJob.shared().distance) Mi"
            distanceTableViewCell.distanceSlider.value = Float(CreateJob.shared().distance)
            return distanceTableViewCell
        default:
            return UITableViewCell()
        }
        
    }
    
    
    
    
}
