//
//  SelectCountryViewController.swift
//
//  Created by Umair Afzal on 29/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import ObjectMapper
import AlamofireImage

protocol SelectCountryViewControllerDelegate {
    func didSelectCuontry(code: String)
}

class SelectCountryViewController: UIViewController {
    
    // MARK: - Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    
    var delegate: SelectCountryViewControllerDelegate?
    var countryList = Mapper<CountryCodes>().map(JSON: [:])!
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.tableFooterView = UIView()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        ///self.setupLargeNavigationbar(title: "Country Codes".localized, detail: "", icon: nil)
        setUPNavigationbar(title: "Country Codes".localized, detail: "", viewController: self)
    }
    
    // MARK: - IBActions
    
    
    
    // MARK: - Private Methods
    
    func loadData() {
        Utility.showListLoading(viewController: self)
        
        APIClient.shared.getAllCountryCodes { (result, error) in
            Utility.hideListLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<CountryCodes>().map(JSONObject: result) {
                    self.countryList.countryCodes = data.countryCodes
                    self.tableView.reloadData()
                }
            }
        }
        
    }
}

extension SelectCountryViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return countryList.countryCodes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = CountryTableViewCell.cellForTableView(tableView: tableView)
        cell.countryLabel.text = countryList.countryCodes[indexPath.row].name
        cell.countryCodeLabel.text = countryList.countryCodes[indexPath.row].countryCode
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.dismiss(animated: true, completion: nil)
        
        self.delegate?.didSelectCuontry(code: self.countryList.countryCodes[indexPath.row].countryCode)
    }
}
