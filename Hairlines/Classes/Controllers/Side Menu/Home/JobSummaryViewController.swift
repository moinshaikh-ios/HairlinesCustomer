//
//  JobSummaryViewController.swift
//  TradesMen
//
//  Created by Umer mac on 25/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import CoreLocation
import ObjectMapper
import AWSS3
import SlideMenuControllerSwift

///let successfulPopUp = SuccessfullPopupViewController()
class JobSummaryViewController: UIViewController {
    
    //MARKS:- Variables & Constants
    @IBOutlet weak var saveButton: TradesMenButton!
    
    @IBOutlet weak var cancelButton: TradesMenButton!
    
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var jobDescriptionMainView: UIView!
    @IBOutlet weak var tableView: UITableView!
    
//    let mapCell = MapViewTableViewCell.instanceFromNib()
    let jobDetailsTopCell = JobDetailTopTableViewCell.instanceFromNib()
    let deliveryCostCell = DeliveryCostTableViewCell.instanceFromNib()
    let jobSkillCell = JobDetailsTableViewCell.instanceFromNib()
    let jobScheduleCell = JobDetailsTableViewCell.instanceFromNib()
    let jobLocationCell = JobDetailsTableViewCell.instanceFromNib()
    let workDescriptionCell = JobDetailsTableViewCell.instanceFromNib()
    let addButtonCell = AddButtonTableViewCell.instanceFromNib()
    let jobInstructionCell = JobInstructionTableViewCell.instanceFromNib()
    let jobDetailsBottomCell = JobDetailsBottomTableViewCell.instanceFromNib()
    let addImageCell = AddImageTableViewCell.instanceFromNib()
    
    var showInstructions = false
    var costBreakDown = Mapper<CostBreakDown>().map(JSONObject: [:])!
    var cards = [CreditCards]()
    var dataSource = Mapper<StripeCustomer>().map(JSON: [:])!
    //MARKS:- UIViewController Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.removeLargeNavigationBar()
        ///setupLargeNavigationbar(title: "Appointment Summary", detail: "", icon: nil)
        setUPNavigationbar(title: "Appointment Summary".localized, detail: "", viewController: self)
        setUPUIViewController()
        getCostBreakDown()
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        cancelButton.setTitleColor(#colorLiteral(red: 0.5764705882, green: 0.5843137255, blue: 0.6352941176, alpha: 1), for: .normal)
        cancelButton.backgroundColor = UIColor.white
        cancelButton.borderColor = #colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 1)
        cancelButton.borderWidth = 1
    }
    
    //MARKS:- UIViewController Helper Methods
    
    func setUPUIViewController() {
        
        jobDetailsTopCell.activeButtonsView.isHidden = true
        jobDetailsTopCell.activeButtonsHeight.constant = 0
        jobSkillCell.viewJobDescriptionButton.isHidden = true
        jobSkillCell.viewDescriptionButtonHeight.constant = 0
        jobSkillCell.titleLabel.text = "Services".localized
        jobScheduleCell.viewJobDescriptionButton.isHidden = true
        jobScheduleCell.viewDescriptionButtonHeight.constant = 0
        jobScheduleCell.titleLabel.text = "Appointment Schedule".localized
        
        workDescriptionCell.viewJobDescriptionButton.isHidden = true
        workDescriptionCell.viewDescriptionButtonHeight.constant = 0
        workDescriptionCell.titleLabel.text = "Appointment Description".localized
        workDescriptionCell.editButton.addTarget(self, action: #selector(self.editJobScheduleButtonTapped), for: .touchUpInside)
        
        if(CreateJob.shared().atSpLocation){
            jobLocationCell.editButton.isHidden = true
        }
        jobLocationCell.viewJobDescriptionButton.isHidden = true
        jobLocationCell.viewDescriptionButtonHeight.constant = 0
        jobLocationCell.titleLabel.text = "Appointment Location".localized
       
        deliveryCostCell.deliveryCostLabel.text = "Cost Breakdown".localized
        
        jobInstructionCell.descriptionTextView.isLimitApplicable = true
        jobInstructionCell.descriptionTextView.textViewDelegate = self
        jobDetailsBottomCell.cancelButton.isHidden = true
        addButtonCell.addLineItemButton.addTarget(self, action: #selector(self.addInstructionsButtonTapped(button:)), for: .touchUpInside)
        
        
        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: CreateJob.shared().worker.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURL) {
            jobDetailsTopCell.profileImageView.setImage(withUrl: url, andPlaceholder: #imageLiteral(resourceName: "image_placer"))
        } else {
            jobDetailsTopCell.profileImageView.image = #imageLiteral(resourceName: "image_placer")
        }
        
        /*
        if let url = URL(string: CreateJob.shared().worker.profileImage) {
            jobDetailsTopCell.profileImageView.setImage(inTableCell: jobDetailsTopCell, withUrl: url, placeholder: nil)
        }*/
        
        jobDetailsTopCell.userNameLabel.text = CreateJob.shared().worker.name
        jobDetailsTopCell.userRatingView.settings.fillMode = .precise
        jobDetailsTopCell.userRatingView.rating = CreateJob.shared().worker.avgRating
        jobDetailsTopCell.userRatingLabel.text = CreateJob.shared().worker.avgRating.stringFormate(withCurrency: false)
        
        let jobTime = Date(timeIntervalSince1970: TimeInterval(CreateJob.shared().jobStartTime))
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a , dd-MM-yyyy"
        let dateString
            = formatter.string(from: jobTime)
        jobSkillCell.serviceImageView.image = #imageLiteral(resourceName: "icon_job")
//        if let surl = URL(string: CreateJob.shared().serviceImage) {
//            jobSkillCell.serviceImageView.setImage(inTableCell: jobDetailsTopCell, withUrl: surl, placeholder: nil)
//        }
        
        if(CreateJob.shared().atUserLocation) {
            jobLocationCell.headingLabel.text = "\(User.shared.city == "" ? CreateJob.shared().city : User.shared.city), \(User.shared.country == "" ? CreateJob.shared().country : User.shared.country)"
            jobLocationCell.descriptionLabel.text = User.shared.permanentAddress == "" ?  CreateJob.shared().primaryAddress : User.shared.permanentAddress
        jobLocationCell.serviceImageView.image = #imageLiteral(resourceName: "icon_address")
        jobLocationCell.editButton.addTarget(self, action: #selector(self.editLocationButtonTapped), for: .touchUpInside)
        
         } else {
            
            jobLocationCell.headingLabel.text = "\(CreateJob.shared().selectedSp.spCity), \(CreateJob.shared().selectedSp.spCountry)"
            jobLocationCell.descriptionLabel.text = CreateJob.shared().selectedSp.spPrimaryAddress
            jobLocationCell.serviceImageView.image = #imageLiteral(resourceName: "icon_address")
            jobLocationCell.editButton.addTarget(self, action: #selector(self.editLocationButtonTapped), for: .touchUpInside)
            
        }
        
        if CreateJob.shared().isJobOfferedFor == 0 {
            jobSkillCell.headingLabel.text = CreateJob.shared().serviceName
            jobSkillCell.descriptionLabel.text = "\(CreateJob.shared().servicesName)\n\(CreateJob.shared().subServiceName)"
            jobSkillCell.editButton.isHidden = false
        } else if CreateJob.shared().isJobOfferedFor == 1 {
            jobSkillCell.headingLabel.text = CreateJob.shared().serviceName
            ///jobSkillCell.descriptionLabel.text = "Consult Hairstylist Services"
            jobSkillCell.descriptionLabel.isHidden = true
            jobSkillCell.editButton.isHidden = true
        }
        
        
        jobSkillCell.editButton.addTarget(self, action: #selector(self.editRequiredSkillsButtonTapped), for: .touchUpInside)
        
        jobScheduleCell.headingLabel.text = dateString
        
        if CreateJob.shared().isJobOfferedFor == 0 {
            
            jobScheduleCell.descriptionLabel.text = "For \(CreateJob.shared().serviceName) service."
            
        } else if CreateJob.shared().isJobOfferedFor == 1 {
            
            
            jobScheduleCell.descriptionLabel.isHidden = true
            
        }
        
        jobScheduleCell.descriptionLabel.text = "For \(CreateJob.shared().serviceName) service."
        jobScheduleCell.serviceImageView.image = #imageLiteral(resourceName: "icon_schedule")
        jobScheduleCell.editButton.addTarget(self, action: #selector(self.editDescriptionButtonTapped(button:)), for: .touchUpInside)
        
        workDescriptionCell.headingLabel.text = "Description".localized
        workDescriptionCell.descriptionLabel.text = CreateJob.shared().descriptionText
        workDescriptionCell.serviceImageView.image = #imageLiteral(resourceName: "icon_description")
        
        jobDetailsBottomCell.postJobButton.addTarget(self, action: #selector(self.postJobButtonTapped), for: .touchUpInside)

        addImageCell.addImageButton.addTarget(self, action: #selector(self.addImageTapped), for: .touchUpInside)
        
        let secturedURLs = AWSService().getPreSignedURL(S3DownloadKeyName: CreateJob.shared().stylePreferenceImage.replacingOccurrences(of: kS3Prefix, with: ""))
        
        if let url = URL(string: secturedURLs) {
            addImageCell.addedImageView.setImage(withUrl: url, andPlaceholder: nil)
            self.addImageCell.addedImageView.isHidden = false
            self.addImageCell.addImageButton.isHidden = true
        }
        
        tableView.reloadData()
        loadData(shouldShowLoader: false)
    }
    
    func loadData(shouldShowLoader: Bool = true) {
        dataSource.getStripeCustomer(viewController: self) { [weak self] (result, error) in
            guard let self = self else { return }
            
            if error == nil {
                self.cards = result.cards
                self.tableView.reloadData()
            }
        }
    } 
    
    func getCostBreakDown() {
        Utility.showLoading(viewController: self)
        
        APIClient.shared.getEstimatedCostBreakdown (promocode: UserDefaults.standard.string(forKey: kPromoCodeApplied) ?? "", spProfileId: CreateJob.shared().worker.id){ (result, error) in
            Utility.hideLoading(viewController: self)
             
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<CostBreakDown>().map(JSONObject: result) {
                    
                    self.costBreakDown = data
                    self.deliveryCostCell.ammountLabel.text = data.totalAmount.stringFormate()
                }
            }
        }
    }
    
    
    
    @IBAction func saveButtonTapped(_ sender: Any) {
        CreateJob.shared().descriptionText = descriptionTextView.text
        jobDescriptionMainView.isHidden = true
        
        tableView.reloadData()
    }
    
    @IBAction func cancelButtonTapped(_ sender: Any) {
        jobDescriptionMainView.isHidden = true
        
    }
    //MARKS:- Selector Methods
    
    @objc func addInstructionsButtonTapped(button:UIButton) {
        showInstructions = true
        
        UIView.setAnimationsEnabled(false)
        tableView.reloadData()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            UIView.setAnimationsEnabled(true)
        }
    }
    
    @objc func postJobButtonTapped(button : UIButton) {
        let currentTime = Date().timeIntervalSince1970
        if CreateJob.shared().jobStartTime <= currentTime {
            NSError.showErrorWithMessage(message: "Please select future time", viewController: self)
            return
        }
        CreateJob.shared().specialInstruction = jobInstructionCell.descriptionTextView.text!
        
        Utility.showLoading(viewController: self)
        
        APIClient.shared.postJob { (result, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                let successfulPopUp = SuccessfullPopupViewController()
                successfulPopUp.delegate = self
                successfulPopUp.modalPresentationStyle = .overCurrentContext
                self.present(successfulPopUp, animated: true, completion: nil)
                //CreateJob.destroy()
                CreateJob.destroy()
                Utility.clearPromoCode()
            }
        }
    }
    
    @objc func editLocationButtonTapped(button : UIButton) {
        let setLocationViewController = SetLocationViewController()
        setLocationViewController.addCustomBackButton(isLargeNavigation: true)
        setLocationViewController.isServiceAddress = true
        setLocationViewController.isFromJobDetail = true
        setLocationViewController.getBackToSuggestedBarbers = true
        self.navigationController?.pushViewController(setLocationViewController, animated: true)
    }
    
    @objc func editRequiredSkillsButtonTapped(button : UIButton) {
        
        if CreateJob.shared().isOldJob
        {
            if let rootVC = UIApplication.shared.keyWindow?.rootViewController {
                
                if rootVC.isKind(of: SlideMenuController.self) {
                    CreateJob.destroy()
                    ((rootVC as! SlideMenuController).leftViewController as! SideMenuViewController).changeViewController(LoggedInLeftMenu.home)
                    
                }
            }
        }
        else
        {
        CreateJob.destroy()
        self.navigationController?.popTo(viewController: CategoriesViewController.self)
        }
    }
    
    @objc func editJobScheduleButtonTapped(button : UIButton) {
        
        jobDescriptionMainView.isHidden = false
        descriptionTextView.text = CreateJob.shared().descriptionText
    }
    
    @objc func editDescriptionButtonTapped(button : UIButton) {
        if CreateJob.shared().isOldJob
        {
            let userJobDetailViewController = UserJobDetailViewController()
            userJobDetailViewController.addCustomBackButton(isLargeNavigation: true)
            self.navigationController?.pushViewController(userJobDetailViewController, animated: true)
        }
        else
        {
        self.navigationController?.popTo(viewController: UserJobDetailViewController.self)
        }
    }
    
    @objc func addImageTapped() {
        Utility.presentImagePicker(viewController: self)
    }
}

extension JobSummaryViewController: UITableViewDataSource, UITableViewDelegate {
    
    //MARKS:- UITableVIew DataSource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch indexPath.row {
//        case 0:
//            return mapCell
            
        case 0:
            return jobDetailsTopCell
            
        case 1:
            return deliveryCostCell
            
        case 2:
            return jobLocationCell
    
        case 3:
            return jobSkillCell
            
        case 4:
            return jobScheduleCell
            
        case 5:
            workDescriptionCell.descriptionLabel.text = CreateJob.shared().descriptionText
            return workDescriptionCell
          
        case 6:
            return addImageCell
            
        case 7:
            let cell = PaymentCardTableViewCell.cellForTableView(tableView: tableView, atIndexPath: indexPath)
            
            let defaultCard = cards.filter({$0.isDefaultCard == true}).first
            
            cell.paymentTitleLabel.isHidden = false
            cell.editButton.isHidden = false
            cell.okButton.isHidden = true
            
            if let card = defaultCard {
                cell.cardNoLabel.text = "**** **** **** \(card.lastFour)"
                cell.cardTypeLabel.text = card.brandNameToShow
                cell.cardTypeImageView.image = card.image
            } else {
                cell.cardNoLabel.text = "Add Debit/Credit Card"
                cell.cardTypeImageView.image = #imageLiteral(resourceName: "icon_payment")
            }
            
            return cell
        case 8:
            if showInstructions {
                return jobInstructionCell
            } else {
                return addButtonCell
            }
        default:
            return jobDetailsBottomCell
        }
    }
    
    //MARKS:- UITableView Delegates
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.row == 1 {
            let costBreakDownViewController = CostBreakDownViewController()
            costBreakDownViewController.addCustomBackButton(isLargeNavigation: true)
            costBreakDownViewController.estCostBreakDown = costBreakDown
            costBreakDownViewController.isFromJobDetail = false
            
            self.navigationController?.pushViewController(costBreakDownViewController, animated: true)
        } else if indexPath.row == 6 {
            self.addImageTapped()
        } else if indexPath.row == 7 {
            self.addCardButtonTapped(nil)
        }
    }
}

extension JobSummaryViewController: SuccessfullPopupViewControllerDelegate {
    
    func didTappedContinueButton(viewController: SuccessfullPopupViewController) {
        
        CreateJob.destroy()
        if self.navigationController?.popTo(viewController: CategoriesViewController.self) == false {
            Utility.setupHomeViewController()
        }
    }
}

extension JobSummaryViewController: VTUITextViewDelegate {
    
    func textDidChange(textView: VTUITextView) {
        jobInstructionCell.texCountlabel.text = "\(jobInstructionCell.descriptionTextView.text.count)/200"
    }
}

extension JobSummaryViewController: CardSelectionTableViewCellDelegate {
    
    func addCardButtonTapped(_ sender: UIButton?) {
        let paymentsViewController = PaymentsViewController()
        paymentsViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(paymentsViewController, animated: true)
    }
}

extension JobSummaryViewController :UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    
    // MARK: - UIImagePickerController Delegate
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            
            Utility.showLoading(viewController: self)
            
            APIClient.shared.uploadImage(image: pickedImage, type: .preferenceImages) { (success,imageUrl) in // Upload profile Image
                Utility.hideLoading(viewController: self)
                self.addImageCell.addedImageView.image = pickedImage
                
                self.addImageCell.addedImageView.isHidden = false
                self.addImageCell.addImageButton.isHidden = true
                    
                CreateJob.shared().stylePreferenceImage = imageUrl
            }
        }
        dismiss(animated: true, completion: nil)
        
    }
}
