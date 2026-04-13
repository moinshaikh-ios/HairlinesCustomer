//
//  TermsConditionViewController.swift
//  TradesMen
//
//  Created by Umer mac on 12/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper

class TermsConditionViewController: UIViewController {

    // MARKS:- Varibles & Constants
    @IBOutlet weak var tableVIew: UITableView!
    @IBOutlet weak var continueButton: TradesMenButton!
    var isFromSideMenu = false
    
    var options = [Reason]()
    
    var dataSource = Mapper<TermsCondition>().map(JSONObject: [:])!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if isFromSideMenu {
            
            continueButton.isHidden = true
            
            APIClient.shared.getTermsConditionUpdate({ (res, err) in
                
                if err != nil {
                    Utility.hideLoading(viewController: self)
                    err?.showErrorBelowNavigation(viewController: self)
                    
                } else {
                    
                    if let termsData = Mapper<TermsCondition>().map(JSONObject: res) {
                        self.dataSource = termsData
                        
                        var tempObject = Mapper<Reason>().map(JSONObject: [:])!
                        tempObject.id = self.dataSource.termAndConditionId
                        tempObject.reason = "Terms & Condition".localized
                        tempObject.descriptionText = self.dataSource.termAndConditionDescription
                        tempObject.isSelected = false
                        
                        self.options.append(tempObject)
                        
                        tempObject = Mapper<Reason>().map(JSONObject: [:])!
                        tempObject.id = self.dataSource.privacyPolicyId
                        tempObject.reason = "Privacy Policy".localized
                        tempObject.descriptionText = self.dataSource.privacyPolicyDescription
                        tempObject.isSelected = false
                        
                        self.options.append(tempObject)
                        
                        
                        // Do any additional setup after loading the view.
                        if self.dataSource.privacyPolicyId.isEmpty || !self.dataSource.isPrivacyPolicyUpdated {
                            self.options.removeLast()
                            
                        } else if self.dataSource.termAndConditionId.isEmpty || !self.dataSource.isTermAndConditionUpdated {
                            self.options.removeFirst()
                        }
                        
                        self.tableVIew.reloadData()
                    }
                }
            })
            
        } else {
            
            var tempObject = Mapper<Reason>().map(JSONObject: [:])!
            tempObject.id = dataSource.termAndConditionId
            tempObject.reason = "Terms & Condition".localized
            tempObject.descriptionText = dataSource.termAndConditionDescription
            tempObject.isSelected = false
            
            options.append(tempObject)
            
            tempObject = Mapper<Reason>().map(JSONObject: [:])!
            tempObject.id = dataSource.privacyPolicyId
            tempObject.reason = "Privacy Policy".localized
            tempObject.descriptionText = dataSource.privacyPolicyDescription
            tempObject.isSelected = false
            
            options.append(tempObject)
            
            
            // Do any additional setup after loading the view.
            if dataSource.privacyPolicyId.isEmpty || dataSource.isPrivacyPolicyUpdated {
                options.removeLast()
                
            } else if dataSource.termAndConditionId.isEmpty  || dataSource.isTermAndConditionUpdated {
                options.removeFirst()
            }
            
            tableVIew.reloadData()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: "Terms & Conditions and Privacy Policy".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Terms & Conditions and Privacy Policy".localized, detail: "", viewController: self)
    }
    
    // MARK:- IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        
        if options.filter({$0.isSelected == false}).count > 0 {
            NSError.showErrorWithMessage(message: "Please read and accept to our terms & policies", viewController: self)
            return
        }
        Utility.showLoading(viewController: self)
        APIClient.shared.updateTermsCondition( isTermAndConditionUpdate: dataSource.isTermAndConditionUpdated, isPrivacyPolicyUpdate:dataSource.isPrivacyPolicyUpdated) { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                self.navigationController?.dismiss(animated: true, completion: nil)
            }
        }
        
    }
    
    
    // MARK:- Selectors
    
    @objc func didTappedRadioButton(button: UIButton) {
        
        options[button.tag].isSelected = !options[button.tag].isSelected
        
        tableVIew.reloadData()
    }
    
}

extension TermsConditionViewController:UITableViewDelegate,UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return options.count
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = LanguageTableViewCell.cellForRow(at: tableVIew, indexPath: indexPath)
        cell.languageNameLabel.text = options[indexPath.row].reason
        cell.radioButton.addTarget(self, action: #selector(self.didTappedRadioButton), for: .touchUpInside)
        cell.radioButton.tag = indexPath.row
        cell.forwardImageView.isHidden = false
        
        if options[indexPath.row].isSelected {
            
            cell.radioImageView.image = #imageLiteral(resourceName: "checkbox_checked")
            
        } else {
            cell.radioImageView.image = #imageLiteral(resourceName: "unfilled_radio")
        }
        
        if isFromSideMenu {
            cell.radioImageView.isHidden = true
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let webViewController = WebViewController()
        webViewController.isTermsPolicy = true
        webViewController.titleText = options[indexPath.row].reason
        webViewController.htmlString = options[indexPath.row].descriptionText
        webViewController.addCustomBackButton()

        self.navigationController?.pushViewController(webViewController, animated: true)
    }
}
