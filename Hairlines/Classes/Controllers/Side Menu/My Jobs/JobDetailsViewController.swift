//
//  JobDetailsViewController.swift
//  TradesMen
//
//  Created by Umer mac on 26/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper
import CoreLocation
import AWSS3

class JobDetailsViewController: UIViewController {

    //MARKS:- Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var topViewHeightConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var timerLabel: UILabel!
    
    let jobDetailsTopCell = JobDetailTopTableViewCell.instanceFromNib()
    let delieveryCostcell = DeliveryCostTableViewCell.instanceFromNib()
    let jobSkillCell = JobDetailsTableViewCell.instanceFromNib()
    let jobLocationCell = JobDetailsTableViewCell.instanceFromNib()
    let workDescriptionCell = JobDetailsTableViewCell.instanceFromNib()
    let jobDetailsBottomCell = JobDetailsBottomTableViewCell.instanceFromNib()
    
    var dataSource = Mapper<JobDetail>().map(JSONObject: [:])!
    var jobId = ""
    var isPastJob = false
    var isFirstLoad = true
    var serviceHourlyRate: Float = 0.0
    
    var twillioCallData: TwillioCallData?
    var toCallerID: String?
    
    //MARKS:- UIViewControler Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUPUIViewController()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.delegate = self
        loadData()
        ///self.setupLargeNavigationbar(title: isPastJob ? "Appointment Detail".localized : "Appointment Detail".localized, detail: "", icon: nil)
        setUPNavigationbar(title: isPastJob ? "Appointment Detail".localized : "Appointment Detail".localized, detail: "", viewController: self)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    
    }

    //MARKS:- UIViewControler Helper Methods
    
    func setUPUIViewController() {
        
        self.topView.isHidden = true
        self.topViewHeightConstraint.constant = 0
        
        jobDetailsTopCell.delegate = self
        
        jobSkillCell.editButton.isHidden = true
        jobSkillCell.viewJobDescriptionButton.isHidden = true
        jobSkillCell.viewDescriptionButtonHeight.constant = 0
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(serviceImageTapped))
        jobSkillCell.serviceImageView.isUserInteractionEnabled = true
        jobSkillCell.serviceImageView.addGestureRecognizer(tapGesture)
        
        
        jobLocationCell.editButton.isHidden = true
        jobLocationCell.viewJobDescriptionButton.isHidden = true
        jobLocationCell.viewDescriptionButtonHeight.constant = 0
       
        workDescriptionCell.editButton.isHidden = true
        
        jobDetailsBottomCell.cancelButton.addTarget(self, action: #selector(cancelJobButtonTapped(button:)), for: .touchUpInside)
        jobDetailsBottomCell.postJobButton.isHidden = true
        
        jobSkillCell.titleLabel.text = "Services".localized
        jobLocationCell.titleLabel.text = "Appointment Location".localized
        workDescriptionCell.titleLabel.text = "Appointment Description".localized
        delieveryCostcell.deliveryCostLabel.text = "Cost Breakdown".localized
        
        jobLocationCell.serviceImageView.image = #imageLiteral(resourceName: "icon_address")
        workDescriptionCell.serviceImageView.image = #imageLiteral(resourceName: "icon_description")
    }
    
    func loadData() {
        
        dataSource.getJobDetails(viewController: self, jobId: jobId) { (result, error) in
            
            if error == nil {
                self.isFirstLoad = false
                self.dataSource = result
                if(result.provideServiceInPremises == true){
                    self.jobLocationCell.editButton.setImage(#imageLiteral(resourceName: "icon_navigation"), for: .normal)
                    self.jobLocationCell.editButton.isHidden = false
                    self.jobLocationCell.editButton.addTarget(self, action: #selector(self.moveToMap(sender:)), for: .touchUpInside)
                }else{
                    self.jobLocationCell.editButton.isHidden = true
                }

                
                if result.messageCount == 0 {
                    self.jobDetailsTopCell.messageButton.setTitle("Message".localized, for: .normal)
                    self.jobDetailsTopCell.messageCountLabel.isHidden = true
                    
                } else {
                    self.jobDetailsTopCell.messageCountLabel.isHidden = false
                    self.jobDetailsTopCell.messageCountLabel.text = "\(self.dataSource.messageCount)"
                }
                
                if self.isPastJob {
                    DispatchQueue.main.async {
                        self.jobDetailsTopCell.callButton.isHidden = true
                        self.jobDetailsTopCell.separatorView.isHidden = true
                    }
                }
                
                /// service view
//                self.jobSkillCell.serviceImageView.image = #imageLiteral(resourceName: "icon_job")
//                self.jobSkillCell.headingLabel.text = result.serviceName
//                self.jobSkillCell.descriptionLabel.text = result.serviceDescription
//                
                
                if self.dataSource.costBreakDown.serviceName.first != nil {
                    if let imageToShow = self.dataSource.costBreakDown.serviceName[0].subServiceId?.subServiceImage {
                        self.jobSkillCell.serviceImageView.af_setImage(withURL: URL(string: imageToShow)!)
                    }
                    
                    self.jobSkillCell.headingLabel.text = self.dataSource.costBreakDown.serviceName[0].subServiceId?.serviceId?.serviceName ?? ""
                    
                    self.jobSkillCell.descriptionLabel.text = self.dataSource.costBreakDown.serviceName.map{$0.subServiceId?.subServiceName ?? ""}.joined(separator: ", ") + "\n" + (self.dataSource.costBreakDown.serviceName[0].subServiceId?.serviceId?.serviceDescription ?? "")
                }
                
                
                let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: result.profileImage.replacingOccurrences(of: kS3Prefix, with: ""))
                
                if let profileImage =  URL(string: secturedURL) {
                    self.jobDetailsTopCell.profileImageView.setImage(inTableCell: self.jobDetailsTopCell, withUrl: profileImage, placeholder: #imageLiteral(resourceName: "image_placer"))
                }
                
                self.jobDetailsTopCell.userNameLabel.text = result.name
                self.jobDetailsTopCell.userRatingLabel.text = result.avgRating.stringFormate(withCurrency: false)
                self.jobDetailsTopCell.userRatingView.settings.fillMode = .precise
                self.jobDetailsTopCell.userRatingView.rating = Double(result.avgRating)
                
                self.jobLocationCell.headingLabel.text = "\(result.city), \(result.country)"
                self.jobLocationCell.descriptionLabel.text = result.primaryAddress
                
                self.workDescriptionCell.headingLabel.text = "Description".localized
                self.workDescriptionCell.descriptionLabel.text = result.workDescription
                
                self.delieveryCostcell.ammountLabel.text = result.totalAmount.stringFormate()
                
                if result.specialInstruction.isEmpty {
                    self.workDescriptionCell.viewJobDescriptionButton.isHidden = true
                    self.workDescriptionCell.viewDescriptionButtonHeight.constant = 0
                }
                
                self.workDescriptionCell.viewJobDescriptionButton.addTarget(self, action: #selector(self.viewDescription), for: .touchUpInside)
                
                self.tableView.reloadData()
                
                
                self.twillioCallData = TwillioCallData(callerName: result.name, callerProfileImage: result.profileImage)
                self.toCallerID =  result.spTwilioUserId
                
            }
        }
    }
    
   @objc func moveToMap(sender:UIButton) {
        Utility.openMapApplication(desitenationLat: "\(dataSource.workerLat)", desitenationLong: "\(dataSource.workerLong)")
    }
    
    
    @objc func serviceImageTapped() {
        print("Open images list")

        let controller = UIViewController()
        controller.view.backgroundColor = .black
//        controller.modalPresentationStyle = .fullScreen

        // Scroll view
        let scrollView = UIScrollView()
        scrollView.isPagingEnabled = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        controller.view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: controller.view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: controller.view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: controller.view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: controller.view.trailingAnchor)
        ])

        // Stack view inside scroll view
        let stackView = UIStackView()
        stackView.axis = .horizontal // Change to .horizontal for horizontal scroll
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
//            stackView.widthAnchor.constraint(equalTo: controller.view.widthAnchor) // For vertical scroll
        ])
        
        let namesList = dataSource.costBreakDown.serviceName.map{$0.subServiceId?.subServiceName ?? ""} //dataSource.serviceName
        let allURLs = dataSource.costBreakDown.serviceName.map{$0.subServiceId?.subServiceImage ?? ""}
        
        
        for (index, urlString) in allURLs.enumerated() {
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFit
            imageView.clipsToBounds = true
            imageView.backgroundColor = .black
            imageView.translatesAutoresizingMaskIntoConstraints = false

            // Add to stack view first
            stackView.addArrangedSubview(imageView)

            // Set full screen constraints
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalTo: controller.view.widthAnchor),
                imageView.heightAnchor.constraint(equalTo: controller.view.heightAnchor)
            ])

            // Label for service name
            let label = UILabel()
            label.text = namesList[index]
            label.textColor = .white
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
            label.backgroundColor = UIColor.black.withAlphaComponent(0.5) // Optional for visibility
            label.layer.cornerRadius = 6
            label.clipsToBounds = true
            label.translatesAutoresizingMaskIntoConstraints = false

            imageView.addSubview(label)

            // Constraints to bottom-center the label inside the imageView
            NSLayoutConstraint.activate([
                label.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -100),
                label.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
                label.heightAnchor.constraint(equalToConstant: 30),
                label.widthAnchor.constraint(lessThanOrEqualTo: imageView.widthAnchor, multiplier: 0.9)
            ])

            
            // Load image
            if let url = URL(string: urlString) {
                DispatchQueue.global().async {
                    if let data = try? Data(contentsOf: url),
                       let image = UIImage(data: data) {
                        DispatchQueue.main.async {
                            imageView.image = image
                        }
                    }
                }
            }
        }

//        // Close button
//        let closeButton = UIButton(type: .system)
//        closeButton.setTitle("Close", for: .normal)
//        closeButton.setTitleColor(.white, for: .normal)
//        closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
//        closeButton.layer.cornerRadius = 10
//        closeButton.translatesAutoresizingMaskIntoConstraints = false
//        controller.view.addSubview(closeButton)
//
//        NSLayoutConstraint.activate([
//            closeButton.topAnchor.constraint(equalTo: controller.view.safeAreaLayoutGuide.topAnchor, constant: 20),
//            closeButton.leadingAnchor.constraint(equalTo: controller.view.leadingAnchor, constant: 20),
//            closeButton.widthAnchor.constraint(equalToConstant: 80),
//            closeButton.heightAnchor.constraint(equalToConstant: 40)
//        ])
//
//        closeButton.addTarget(self, action: #selector(dismissImageViewer), for: .touchUpInside)

        self.present(controller, animated: true)
    }

    @objc func dismissImageViewer() {
        self.presentedViewController?.dismiss(animated: true)
    }

    
    //MARK:- Selectors
    
    @objc func cancelJobButtonTapped(button:UIButton) {
        
        let jobCancellationPermissionViewController = JobCancellationPermissionViewController()
        jobCancellationPermissionViewController.modalPresentationStyle = .overCurrentContext
        jobCancellationPermissionViewController.jobId = dataSource.jobId
        jobCancellationPermissionViewController.dismissCompletionBlock = {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: { [weak self] in
                guard let self = self else { return }
                let cancellationReasonsViewController = CancellationReasonsViewController()
                cancellationReasonsViewController.modalPresentationStyle = .overCurrentContext
                cancellationReasonsViewController.jobId = self.dataSource.jobId
                cancellationReasonsViewController.delegate = self
                self.present(cancellationReasonsViewController, animated: false, completion: nil)
            })
        }
        self.present(jobCancellationPermissionViewController, animated: false, completion: nil)
    }
    
    @objc func viewDescription(button:UIButton) {
        let jobInstructionView = JobInstructionView()
        jobInstructionView.instructions = dataSource.specialInstruction
        jobInstructionView.modalPresentationStyle = .overCurrentContext
        
        self.present(jobInstructionView, animated: true, completion: nil)
    }

}

extension JobDetailsViewController : UITableViewDataSource, UITableViewDelegate {
    
    //MARKS:- UITableViewDataSource Methods
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if isFirstLoad {
            return 0
            
        } else {
            return  (dataSource.spJobStatus < 5) ? dataSource.statusArray.count + 2 :dataSource.statusArray.count + 1
        }
        
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0 {
            
            return 5
            
        } else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        
        if section == 0 || (section == tableView.numberOfSections - 1 && dataSource.spJobStatus < 5){
            return 0
        }
        
        return 31
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        if section == 0 || (section == tableView.numberOfSections - 1 && dataSource.spJobStatus < 5){
            return UIView()
            
        } else {
            let stat = dataSource.statusArray[section - 1]
            let points = ["A","B","C","D","E","F"]
            let pickupTime = Date(timeIntervalSince1970: TimeInterval(stat.jobTime))
            let formatter = DateFormatter()
            formatter.dateFormat = "hh:mm a , dd-MM-yyyy"
            let dateString = formatter.string(from: pickupTime)
            
            switch stat.spStatus {
            case 3:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                header.configureCell(cellType: "Start", text: "Start".localized, locationIndex: "0")
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header
                
            case 4:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                header.configureCell(cellType: "Arrived", text: "Arrived".localized, locationIndex: points[section - 2])
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header
                
            case 5:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                
                if dataSource.isJobConsultant {
                    
                    header.configureCell(cellType: "Start Consultation", text: "Start Consultation".localized, locationIndex: dataSource.provideServiceInPremises ? points[section - 1] : points[section - 2] )
                } else {
                    
                    header.configureCell(cellType: "Start Appointment", text: "Start Appointment".localized, locationIndex: dataSource.provideServiceInPremises ? points[section - 1] : points[section - 2] )
                    
                }
                
                
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header
                
            case 6,7:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                header.configureCell(cellType: "Appointment Completed", text: "Appointment Completed".localized, locationIndex:  dataSource.provideServiceInPremises ? points[section - 1] : points[section - 2])
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header

            case 8:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                header.configureCell(cellType: "Cancel", text: "Rejected".localized, locationIndex: "0")
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header
                
            case 9:
                let header = PickupSectionTableViewCell.cellForTableView(tableView: tableView)
                header.configureCell(cellType: "Cancel", text: "Cancelled".localized, locationIndex: "0")
                header.pickDropTimeLabel.text = dateString
                header.pickDropTimeLabel.isHidden = false
                header.tickImageView.isHidden = false
                return header
                
            default:
                return PickupSectionTableViewCell.cellForTableView(tableView: tableView)
            }
            
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0 {
            
                switch indexPath.row {
                
               case 0:
                    
                    if isPastJob {
                        jobDetailsTopCell.callButton.isEnabled = false
                        
                    } else {
                        
                        if dataSource.spJobStatus >= JobStatus.Completed.rawValue {
                            jobDetailsTopCell.callButton.isEnabled = false
                            
                        } else {
                            jobDetailsTopCell.callButton.isEnabled = true
                        }
                        
                    }
                    
                    return jobDetailsTopCell
                    
                case 1:
                    return delieveryCostcell
    
                case 2:
                    return jobSkillCell
                    
                case 3:
                    return jobLocationCell
                    
                case 4:
                    if !dataSource.stylePreferenceImage.isEmpty, let url = URL(string: dataSource.stylePreferenceImage) {
                        
                        let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: dataSource.stylePreferenceImage.replacingOccurrences(of: kS3Prefix, with: ""))
                        
                        if let imgURL = URL(string: secturedURL) {
                        workDescriptionCell.referenceImageView.af_setImage(withURL: imgURL)
                        }
                        workDescriptionCell.referenceViewHeightConstraint.constant = 140
                        workDescriptionCell.referenceView.isHidden = false
                        
                    } else {
                        workDescriptionCell.referenceViewHeightConstraint.constant = 0
                        workDescriptionCell.referenceView.isHidden = true
                    }
                    
                    return workDescriptionCell
                    
                default:
                    return UITableViewCell()
                }
            
        } else if (indexPath.section == tableView.numberOfSections - 1 && dataSource.spJobStatus < 5) {
            return jobDetailsBottomCell
            
        } else {
            let cell = PickupTableViewCell.cellForTableView(tableView: tableView)
            let stat = dataSource.statusArray[indexPath.section - 1]
            cell.addressTitleLabel.text = stat.description
            
            if indexPath.section == dataSource.statusArray.count {
                cell.dotsView.isHidden = true
                
            } else {
                cell.dotsView.isHidden = false
            }
            return cell
        }
    }
    
    //MARKS:- UITableViewDelegate Methods
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        isPastJob &&
        
        if indexPath.section == 0 && indexPath.row == 1 {
            let costBreakDownViewController = CostBreakDownViewController()
            costBreakDownViewController.addCustomBackButton(isLargeNavigation: true)
            costBreakDownViewController.dataSource = self.dataSource
            costBreakDownViewController.isFromJobDetail = true
            costBreakDownViewController.spProfileId = dataSource.spProfileId
            costBreakDownViewController.serviceHourlyRate = serviceHourlyRate
            self.navigationController?.pushViewController(costBreakDownViewController, animated: true)
        }
    }
}

extension JobDetailsViewController: CancellationReasonsViewControllerDelegate {
    
    func didTappedCancell() {
        self.navigationController?.popViewController(animated: true)
    }
}

extension JobDetailsViewController: ApplicationMainDelegate {
    
    func didRecievejobTimeOutEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveNotificationFromAdminEvent(data: UserPushNotitfication) {
        
    }
    
    func didRecieveAdminCompleteJobEvent(data: UserPushNotitfication) {
        
        if data.jobId == self.jobId {
            let jobCompletedPopupViewController = JobCompletedPopupViewController()
            jobCompletedPopupViewController.modalPresentationStyle = .overCurrentContext
            jobCompletedPopupViewController.delegate = self
            jobCompletedPopupViewController.dataSource = self.dataSource
           
            self.present(jobCompletedPopupViewController, animated: true, completion: nil)
        }
    }
    
    func didReceiveNewMessageEvent(message: Message) {
        dataSource.messageCount  = dataSource.messageCount + 1
        self.jobDetailsTopCell.messageCountLabel.isHidden = false
        self.jobDetailsTopCell.messageCountLabel.text = "\(self.dataSource.messageCount)"
    }
    
    func didRecieveSpOfferAcceptedEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpOfferRejectedEvent(data: UserPushNotitfication) {
        
        if dataSource.jobId == data.jobId {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func didRecieveSpOnWayEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpArrivedEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpStartJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpCompleteJobEvent(data: UserPushNotitfication) {
        isPastJob = true
        didBecomeActive()
    }
    
    func didRecieveSpCancelJobEvent(data: UserPushNotitfication) {
        isPastJob = true
        didBecomeActive()
    }
    
    func didRecieveSpResumeJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpPauseJobEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpLocationTrackingEvent(data: UserPushNotitfication) {
        dataSource.workerLat = data.latitude
        dataSource.workerLong = data.longitude
    }
    
    func didRecieveSpAddLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    func didRecieveSpConsultServiceEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didRecieveSpDeleteLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    func didRecieveSpUpdateLineItemEvent(data: UserPushNotitfication) {
        didBecomeActive()
    }
    
    func didBecomeActive() {
        loadData()
    }
}

extension JobDetailsViewController: JobCompletedPopupViewControllerDelegate {
    
    func didTappedSubmitButton(rating: Int, viewController: UIViewController) {
        loadData()
    }
}

extension JobDetailsViewController : JobDetailTopTableViewCellDelegate {
    
    func didTappedCallButton() {
//        Utility.openDialerWith(number: dataSource.phoneNumber)
        
        //let appDelegate = UIApplication.shared.delegate as! AppDelegate
        //appDelegate.showVoiceCallViewController(lastCallData: self.twillioCallData,toCallerID: self.toCallerID, shouldMakeCall: true)
        
        let dialer = URL(string: "tel://\(dataSource.phoneNumber)")
        if let dialerURL = dialer {
            UIApplication.shared.open(dialerURL)
        }
        
    }
    
    func didTappedMessageButton() {
        
        let chatViewController = CustomChatViewController()
        chatViewController.jobId = dataSource.jobId
        chatViewController.addCustomBackButton(isLargeNavigation: true)
        chatViewController.userName = dataSource.name
        chatViewController.userImage = dataSource.profileImage
        
        if dataSource.spJobStatus >= JobStatus.Completed.rawValue {
            chatViewController.isPastChat = true
            
        } else {
            chatViewController.isPastChat = false
        }
        
        self.navigationController?.pushViewController(chatViewController, animated: true)
    }
}
