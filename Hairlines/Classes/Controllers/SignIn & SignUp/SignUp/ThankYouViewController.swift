//
//  ThankYouViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 11/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class ThankYouViewController: UIViewController {

    //MARK:- Variables & Constants
    
    //MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
       
        // Do any additional setup after loading the view.
    }
    
    //MARK:- UIViewController Helper Methods
    
    func setUpUIViewController() {

    }
    override func viewWillAppear(_ animated: Bool) {
        self.removeLargeNavigationBar()
         self.navigationController?.navigationBar.isHidden = true
    }
    
    //MARK:- IBActions

    @IBAction func startExploringButtonTapped(_ sender: Any) {
        Utility.setupHomeViewController()
    }
}
