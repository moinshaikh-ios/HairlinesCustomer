//
//  JobCompletedPopupViewController.swift
//  BoonDesign
//
//  Created by Zeshan on 26/09/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import Cosmos
import ObjectMapper

protocol JobCompletedPopupViewControllerDelegate {
    func didTappedSubmitButton(rating: Int, viewController: UIViewController)
}

class JobCompletedPopupViewController: UIViewController {

    // MARK: - Variables & Constants
    
    @IBOutlet weak var gratuityAmountTextField: Boon4TextField!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var submitButton: GetTightButton!
    @IBOutlet weak var yourDriverLabel: UILabel!
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var customerRatingView: CosmosView!
    
    @IBOutlet weak var rateView: CosmosView!
    @IBOutlet weak var reviewTextView: UITextView!
    
    var delegate: JobCompletedPopupViewControllerDelegate?
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    var language = [String:String]()
    var gratuity = ""
    
    // MARK: - UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllerUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundView.roundCorners(uiViewCorners: .top, radius: 20)
    }
    
    // MARK: - UIViewController Helper Methods
    
    func setupViewControllerUI() {
        gratuityAmountTextField.textFieldDelegate = self
        ratingLabel.text = String(dataSource.avgRating)
        customerRatingView.settings.fillMode = .precise
        customerRatingView.rating = Double(dataSource.avgRating)
        rateView.settings.fillMode = .precise
        rateView.rating = Double(dataSource.avgRating)
        nameLabel.text = dataSource.name
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: dataSource.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            profileImageView.af_setImage(withURL: url)
        }
    }
    
    // MARK: - IBActions
    
    @IBAction func submitButtonTapped(_ sender: Any) {
        
        /*
        if reviewTextView.text.isEmpty {
            NSError.showErrorWithMessage(message: "Please enter comments".localized, viewController: self)
            return
        }
        *///
        Utility.showLoading(viewController: self)
        
        APIClient.shared.RateSP(review: reviewTextView.text, rating: rateView.rating, jobId: dataSource.jobId, spProfileId: dataSource.spProfileId, gratuity: Double(gratuity) ?? 0.0) { (result, error) in
            Utility.hideLoading(viewController: self)

            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)

            } else {
                self.delegate?.didTappedSubmitButton(rating: Int(self.rateView.rating), viewController: self)
                
                //self.dismiss(animated: true, completion: nil)
                
                Utility.setupHomeViewController()
            }
        }
    }
}

extension JobCompletedPopupViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.dataSource.gratuities.count > 0 ? self.dataSource.gratuities.count + 1 : self.dataSource.gratuities.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = UserJobCollectionViewCell.cellForCollectionView(collectionView: collectionView, atIndexPath: indexPath)
        cell.cellCircleView.layer.masksToBounds = true
        cell.cellCircleView.layer.cornerRadius = 2
        cell.valueLabel.text = indexPath.row == self.dataSource.gratuities.count ? "Other" : "$\(self.dataSource.gratuities[indexPath.row])" // TODO: - purge after backend response
        
        if indexPath.row == self.dataSource.gratuities.count {
              cell.cellCircleView.backgroundColor = #colorLiteral(red: 0.9450980392, green: 0.9450980392, blue: 0.9450980392, alpha: 1)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            cell.cellCircleView.layer.applyShadow()
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if indexPath.row == self.dataSource.gratuities.count, let cell = collectionView.cellForItem(at: indexPath) as? UserJobCollectionViewCell, cell.isSelected {
            gratuityAmountTextField.isHidden = false
            
        } else {
            gratuityAmountTextField.text = nil
            gratuityAmountTextField.isHidden = true
            gratuity = "\(self.dataSource.gratuities[indexPath.row])"
        }
    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if indexPath.row == self.dataSource.gratuities.count{
            return CGSize(width: 76, height: 44)
        }
        return CGSize(width: 56, height: 44)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}

extension JobCompletedPopupViewController: Boon4TextFieldDelegate {
    
    func shouldChangeCharecter(_ textField: UITextField, range: NSRange, string: String) {
        if let text = textField.text {
            gratuity = text + string
        }else{
            gratuity = string
        }
        
    }
}
