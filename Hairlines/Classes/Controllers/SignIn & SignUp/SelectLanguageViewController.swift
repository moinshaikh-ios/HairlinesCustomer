//
//  SelectLanguageViewController.swift
//  TradesMen Worker
//
//  Created by Umer mac on 09/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class SelectLanguageViewController: UIViewController {

    //MARK:- Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var continueButton: TradesMenButton!
    @IBOutlet weak var haveAnAccountLabel: UILabel!
    @IBOutlet weak var signInButton: UIButton!
    
    var isShownOnLaunch = false
    
    
    
    //MARK:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()

        ///self.setupLargeNavigationbar(title: "Language", detail: "", icon: nil)
        setUPNavigationbar(title: "Language".localized, detail: "", viewController: self)
    }
    
    //MARK:- UIViewController Helper Methods



    //MARK:- IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        
        
        if UserDefaults.standard.bool(forKey: kIsUserLoggedIn) == true {
            User.shared.isLoggedIn = true
            Utility.getUserDataFromDefaults()
            Utility.setupHomeViewController()
            
        } else {
            Utility.setupLoginAsRootViewController()
        }
        
        UIApplication.shared.keyWindow!.backgroundColor = UIColor.white
        
    }
    
    @IBAction func signInButton(_ sender: UIButton) {
    }
    
}

extension SelectLanguageViewController: UITableViewDataSource, UITableViewDelegate {
    
    //MARK:- TableView DataSource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = LanguageTableViewCell.cellForRow(at: tableView, indexPath: indexPath)
        
        if indexPath.row == 0 {
            cell.languageNameLabel.text = "English"
            if User.shared.languageCode == "en/" {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox_filledd")
            } else {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox")
            }
        } else if indexPath.row == 1 {
            cell.languageNameLabel.text = "Estonian"
            if User.shared.languageCode == "et/" {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox_filledd")
            } else {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox")
            }
        } else if indexPath.row == 2 {
            cell.languageNameLabel.text = "Russian"
            if User.shared.languageCode == "ru/" {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox_filledd")
            } else {
                cell.radioImageView.image = #imageLiteral(resourceName: "checkbox")
            }
        }
        
        cell.forwardImageView.isHidden = true
        return cell
    }
    
    //MARK:- TableView Delegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.row == 0 {
            Language.language = Language.english
            User.shared.languageCode = "en/"
            UserDefaults.standard.set(User.shared.languageCode, forKey: "AppLanguage")
        } else if indexPath.row == 1 {
            Language.language = Language.estonish
            User.shared.languageCode = "et/"
            UserDefaults.standard.set(User.shared.languageCode, forKey: "AppLanguage")
        } else if indexPath.row == 2 {
            Language.language = Language.russian
            User.shared.languageCode = "ru/"
            UserDefaults.standard.set(User.shared.languageCode, forKey: "AppLanguage")
        }
        
        tableView.reloadData()
    }
}
