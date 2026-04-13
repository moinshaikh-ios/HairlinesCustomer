//
//  FacilitiesViewController.swift
//  HareCut
//
//  Created by Razi Tiwana on 04/12/2019.
//  Copyright © 2019 HareCut. All rights reserved.
//

import UIKit

class FacilitiesViewController: UIViewController {

    @IBOutlet weak var bottomSheetView: UIView!
    
    @IBOutlet weak var toolTextField: UITextField!
    @IBOutlet weak var textFieldView: UIView!
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var addView: UIView!
    @IBOutlet weak var submitView: UIView!
    
    @IBOutlet weak var submitButton: TradesMenButton!
    
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var bottomSheetHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!
    
    var facilities: [String] = []
    
    var editModeEnabled: Bool = false {
        didSet {
            addView.isHidden = !editModeEnabled
            submitView.isHidden = editModeEnabled
        }
    }
    
    var isFromSideMenu = false
    
    // MARK:- ViewControllers Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        ///setupLargeNavigationbar(title: "Facilities", detail: "", icon: nil)
        setUPNavigationbar(title: "Facilities".localized, detail: "", viewController: self)
        fetchToolsList()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        setUpViewController()
    }
    
    // MARK:- Helper Methods
    
    func setUpViewController() {
        bottomSheetView.roundCorners(uiViewCorners: .top, radius: 2.0)
        textFieldView.addRoundCorners(cornerRadius: 1, borderColor: .clear, borderWidth: 2)
        
        tableView.tableFooterView = UIView()

        if isFromSideMenu {
            tableViewTopConstraint.constant = 0
            topConstraint.isActive = true
//            bottomSheetHeightConstraint.isActive = false
            
            submitButton.setTitle("UPDATE", for: .normal)
        }
    }
    
    func isValid() -> Bool {
        if self.facilities.count == 0 {
            NSError.showErrorWithMessage(message: "Please add at least one facility!".localized, viewController: self, type: .error)
            return false
        }
        
        return true
    }
    
    func updateToolsList() {
        
        Utility.showLoading(viewController: self)
        APIClient.shared.updateFacilities(withTools: self.facilities) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error == nil {
                UserDefaults.standard.set(true, forKey: kFacilitiesUpdated)
                
                if self.isFromSideMenu {
                    NSError.showErrorWithMessage(message: "Facilities updated successfully!".localized, viewController: self, type: .success)
                } else {
                    self.dismiss(animated: true, completion: nil)
                }
            } else {
                error?.showErrorBelowNavigation(viewController: self)
            }
        }
    }
    
    func fetchToolsList() {
        
        APIClient.shared.fetchFacilities { (result, error) in

            if let dictionary = result as? [String: [String]] {
                
                self.facilities = dictionary["facilities"] ?? []
                self.tableView.reloadData()
            }
        }
        
    }
    
    // MARK: - Action Methods
    
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        
        if let newTool = toolTextField.text, !newTool.isEmpty {
            facilities.insert(newTool, at: 0)
            editModeEnabled = false
            
            toolTextField.text = ""
            toolTextField.resignFirstResponder()
            
            self.tableView.reloadData()
        } else {
            NSError.showErrorWithMessage(message: "Add facility name to proceed.".localized, viewController: self, type: .error)
        }
    }
    
    @IBAction func addMoreButtonTapped(_ sender: UIButton) {
        editModeEnabled = true
//        toolTextField.becomeFirstResponder()
    }
    
    @IBAction func submitButtonTapped(_ sender: UIButton) {
        
        if isValid() {
            updateToolsList()
        }
    }
    
}


extension FacilitiesViewController: UITableViewDataSource, UITableViewDelegate {
    
    // MARK: - UITableView Datasource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.facilities.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = CostBreakDownTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
        
        cell.leftLabel.text = self.facilities[indexPath.row]
        cell.rightLabel.text = ""
        cell.leftLabel.textColor = #colorLiteral(red: 0.09019607843, green: 0.08235294118, blue: 0.09019607843, alpha: 1)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        if let cell = cell as? CostBreakDownTableViewCell {
             cell.leftLabel.textColor = #colorLiteral(red: 0.09019607843, green: 0.08235294118, blue: 0.09019607843, alpha: 1)
        }
    }
    
    // MARK: - UITableView Delegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        
        if (editingStyle == .delete) {
           self.facilities.remove(at: indexPath.row)
            self.tableView.reloadData()
        }
    }
}
