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

class JobInstructionView: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var continueButton: TradesMenButton!
    
    var instructions = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 20.0)
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
        detailLabel.text = instructions
    }
    
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        self.dismiss(animated: true) {
           //self.delegate?.didTappedContinueButton(viewController: self)
        }
        
        
    }
    
    // MARK: - Private Methods

}
