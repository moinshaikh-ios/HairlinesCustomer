//
//  WalletViewController.swift
//  Hairlines
//
//  Created by Akbar Khan on 25/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper

class WalletViewController: UIViewController {
    
    @IBOutlet weak var descriptionTitleLabel: UILabel!
    @IBOutlet weak var earningMoneyLabel: UILabel!
    var isFromSideMenu = false
    
    // MARK:- ViewControllers Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUIViewController()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        ///setupLargeNavigationbar(title: "Wallet", detail: "", icon: nil)
        setUPNavigationbar(title: "Wallet".localized, detail: "", viewController: self)
        loadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        
    }
    
    // MARK:- Helper Methods
    
    
    func setUpUIViewController() {
        loadData()
    }
    
    func loadData() {
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.getUserWallet { (result, error) in
            
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let wallet = Mapper<Wallet>().map(JSONObject: result) {
                    self.earningMoneyLabel.text =  wallet.money.stringFormate(withCurrency: true) //stringFormateWithMinusSymbol(withCurrency: true)
                    
                    if wallet.money == 0.0 {
                        self.descriptionTitleLabel.isHidden = true
                    } else {
                        self.descriptionTitleLabel.isHidden = false
                    }
                    
                }
            }
            
        }
        
    }
    
}
