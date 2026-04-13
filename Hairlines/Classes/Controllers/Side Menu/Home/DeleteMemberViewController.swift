//
//  SuccessfullPopupViewController.swift
//  Boon4
//
//  Created by Huzaifa on 9/19/18.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit
import ObjectMapper

//protocol SuccessfullPopupViewControllerDelegate {
//    func didTappedContinueButton(viewController: SuccessfullPopupViewController)
//}

protocol deleteMemberDelegate {
    func didTappedDeleteButton()
}

class DeleteMemberViewController: UIViewController {

    // MARK: - IBOutlets & Variables
    
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var continueButton: TradesMenButton!
    @IBOutlet weak var cancelButton: TradesMenButton!
    var delegate : deleteMemberDelegate?
    
    var instructions = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(instructions)
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 4.0)
        cancelButton.setTitleColor(#colorLiteral(red: 0.5764705882, green: 0.5843137255, blue: 0.6352941176, alpha: 1), for: .normal)
        cancelButton.backgroundColor = UIColor.white
        cancelButton.borderColor = UIColor.buttonPrimary()
        cancelButton.borderWidth = 1
    }
    
    // MARK:- UIViewController Helper Methods
    
    func setupViewControllerUI() {
       
    }
    
    func setupNavigationControllerUI() {
        
    }
    
    // MARK: - Selectors
    
    // MARK: - IBActions
    
    @IBAction func continueButtonTapped(_ sender: Any) {
        
        self.delegate?.didTappedDeleteButton()
    }
    
    @IBAction func cancelButtonTapped(_ sender: Any) {
        
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: - Private Methods

}
