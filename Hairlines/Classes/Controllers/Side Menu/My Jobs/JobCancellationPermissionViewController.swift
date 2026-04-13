//
//  JobCancellationPermissionViewController.swift
//  GetTighenUp
//
//  Created by Zeshan on 26/04/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper

class JobCancellationPermissionViewController: UIViewController {

    @IBOutlet weak var messageLabel: UILabel!
    
    var dataSource = Mapper<Reasons>().map(JSON: [:])!
    var dismissCompletionBlock: (() -> Void)?
    var jobId = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        loadData()
    }
    
    
    // MARK: - IBActions
    
    @IBAction func noButtonTapped(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func yesButtonTapped(_ sender: UIButton) {
        self.dismiss(animated: false, completion: nil)
        dismissCompletionBlock?()
    }
    
    // MARK: - Private Methods
    
    private func loadData() {
        
        self.dataSource.cancellationJobConfirmation(jobId: jobId, viewController: self) { (result, error) in
            
            if error == nil {
                self.messageLabel.text = result.message
            }
        }
    }
}
