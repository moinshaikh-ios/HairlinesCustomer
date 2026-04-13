//
//  UserJobDetailViewController.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 27/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit
import ObjectMapper

class UserJobDetailViewController: UIViewController {

    //MARKs:- Variables & Constants
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var continueButton: GetTightButton!
    
    var movingDescriptionTableViewCell = MovingDescriptionTableViewCell.instanceFromNib()
//    var userJobDetailTableViewCell = UserJobDetailTableViewCell.instanceFromNib()
    
    var selectDateTableViewCell = JobDetailSelectDateTableViewCell.instanceFromNib()
    var selectTimeTableViewCell = JobDetailSelectTimeTableViewCell.instanceFromNib()
    //var subServiceTableViewCell = SubServiceTableViewCell.instanceFromNib()
    var addNewMemberTableViewCell = AddNewMemberTableViewCell.instanceFromNib()
    var newMemberTableViewCell = NewMemberTableViewCell.instanceFromNib()
    var pleaseDescribeTextTableViewCell = PleaseDescribeTextTableViewCell.instanceFromNib()
    
    var isFirstTimeLoad = false
    
    var isFromAddAndUpdateScreen = false
    var membersFound = Mapper<MembersFound>().map(JSON: [:])!
    var facilityTypeCell = NewMemberTableViewCell.instanceFromNib()
    var facilitySqFtCell = NewMemberTableViewCell.instanceFromNib()

    var facilityFound = ["home", "office", "barbershop", "tattoo shop", "apartment", "other"]
    var selectFacilitySqFt = [
        "0–600 sq ft",
        "601–900 sq ft",
        "901–1200 sq ft",
        "1201–1500 sq ft",
        "1501–2000 sq ft",
        "2001–3000 sq ft"
    ]
    let cleanerType = UserDefaults.standard.integer(forKey: "CleanerRequestType")

    
//    var rulerTableViewCell = RulerTableViewCell.instanceFromNib()
//    var locationCell = AppointmentLocationCellTableViewCell.instanceFromNib()
    var notSure = true
    var dates = [CalendarDate]()
    var tierId = ""
    var isComeTier = false
    
    //MARKs:- UIViewController & Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ///setupLargeNavigationbar(title: CreateJob.shared().serviceName.localized, detail: "", icon: nil)
        if isComeTier == true {
            setUPNavigationbar(title: "Cleaning Service", detail: "", viewController: self)
        }else{
            setUPNavigationbar(title: CreateJob.shared().subServiceName, detail: "", viewController: self)
        }
        setUIViewController()
    }
    
    //MARKs:- UIViewController helper Methods

    func setUIViewController() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.reloadData()
        continueButton.setup()

        if !CreateJob.shared().jobId.isEmpty {
            ///des
            movingDescriptionTableViewCell.descriptionTextView.text = CreateJob.shared().descriptionText
        }
        
        movingDescriptionTableViewCell.descriptionTextView.textViewDelegate = self
        movingDescriptionTableViewCell.descriptionTextView.isLimitApplicable = true
        
        let dateComponent = NSDateComponents()
        
        for i in 0..<10 {
            dateComponent.day = i
            let futureDate = Calendar.current.date(byAdding: dateComponent as DateComponents, to: Date())!
            let calendar = Calendar.current
            let calDate = CalendarDate()
            calDate.date = futureDate
            calDate.dateStamp = futureDate.timeIntervalSince1970
            calDate.day = futureDate.dayOfMonth
            calDate.dayName = futureDate.dayOfWeek
            let weekDay = Date().getDayOfWeekFC() ?? 0
            CreateJob.shared().weekDay = weekDay - 1
            let splitTimeZone = String(describing: TimeZone.current).components(separatedBy: " ")
            CreateJob.shared().timeZone =  splitTimeZone[0]
            calDate.monthName = futureDate.monthMedium
            
            dates.append(calDate)
        }
//        userJobDetailTableViewCell.isDateCell = true
//        userJobDetailTableViewCell.dates = dates
//        userJobDetailTableViewCell.delegate = self

        selectTimeTableViewCell.headingLabel.text = "Select Time".localized
        
        tableView.scrollToTop()
//        locationCell.atSpLocation.addTarget(self, action: #selector(setServiceLocation(sender:)), for: .touchUpInside)
//        locationCell.atYourLocation.addTarget(self, action: #selector(setServiceLocation(sender:)), for: .touchUpInside)
        
        
        selectDateTableViewCell.delegate = self
        
        loadData()
    }

    
    
    func loadData() {
        
        Utility.showLoading(viewController: self)
        
        facilityTypeCell.titleLabel.text = "Facility Type"
        facilitySqFtCell.titleLabel.text = "Select Facility sq ft"


        APIClient.shared.getAllNewMembers() { (response, error) in
            Utility.hideLoading(viewController: self)
            
            if error != nil {
                error?.showErrorBelowNavigation(viewController: self)
                
            } else {
                
                if let data = Mapper<MembersFound>().map(JSONObject: response) {
                    
                    self.membersFound = data
                    
                    self.newMemberTableViewCell.tableView.reloadData()
                    
                    if self.isFromAddAndUpdateScreen {
                        self.newMemberTableViewCell.tableViewHeightConstraint.constant = CGFloat(38 * self.membersFound.membersFound.count + 38)
                    }
                    if CreateJob.shared().serviceFor == 1 && self.newMemberTableViewCell.titleLabel.text != "Select Member"
                    {
                        var memFound = false
                        for memberr in self.membersFound.membersFound
                        {
                            if CreateJob.shared().memberId == memberr.id
                            {
                                memFound = true
                                self.newMemberTableViewCell.titleLabel.text = memberr.memberFirstName
                                break
                            }
                        }
                        if !memFound
                        {
                            self.newMemberTableViewCell.titleLabel.text = "Select Member"
                            self.newMemberTableViewCell.titleView.backgroundColor = .clear
                            self.newMemberTableViewCell.titleLabel.textColor = #colorLiteral(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
                            self.newMemberTableViewCell.titleView.borderColor = #colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 1)
                        }
                    }
                    
                    self.tableView.reloadData()
                    self.isFromAddAndUpdateScreen = false
                } else {
                    
                }
            }
        }
    }
    
    
//    @objc func setServiceLocation(sender:UIButton){
//        if sender == locationCell.atSpLocation {
//            sender.setImage(#imageLiteral(resourceName: "checkbox_filledd"), for: .normal)
//            locationCell.atYourLocation.setImage(#imageLiteral(resourceName: "unfilled_radio"), for: .normal)
//            CreateJob.shared().atUserLocation = false
//            CreateJob.shared().atSpLocation = true
//        }else{
//            sender.setImage(#imageLiteral(resourceName: "checkbox_filledd"), for: .normal)
//            locationCell.atSpLocation.setImage(#imageLiteral(resourceName: "unfilled_radio"), for: .normal)
//            CreateJob.shared().atSpLocation = false
//            CreateJob.shared().atUserLocation = true
//        }
//    }
    
    
    // MARK:- IBAction Methods
    

    @IBAction func continueButtonTapped(_ sender: GetTightButton) {
        
        CreateJob.shared().atUserLocation = true
        CreateJob.shared().atSpLocation = false
        
        if facilityTypeCell.titleLabel.text == "Facility Type"{
            NSError.showErrorWithMessage(message: "Please select facility type to proceed.".localized, viewController: self)
            CreateJob.shared().facilityTypeId = ""
            return
        }
        if facilitySqFtCell.titleLabel.text == "Select Facility sq ft" {
            NSError.showErrorWithMessage(message: "Please select facility sq ft to proceed.".localized, viewController: self)
            CreateJob.shared().facilitySqFtId = ""
            return
        }
        if newMemberTableViewCell.titleLabel.text == "Select Member" {
            NSError.showErrorWithMessage(message: "Please select member to proceed.".localized, viewController: self)
            CreateJob.shared().memberId = ""
            return
        }
        /*
        else if movingDescriptionTableViewCell.descriptionTextView.text.isEmpty {
            NSError.showErrorWithMessage(message: "Please enter description to proceed.".localized, viewController: self)
            return
        }*///
        
        
        
        if CreateJob.shared().atUserLocation == false && CreateJob.shared().atSpLocation == false {
            NSError.showErrorWithMessage(message: "Please specify where you want to scedule your appointment.".localized, viewController: self)
            return
        }
        
//        if rulerTableViewCell.totalNumberOfCells < 5 {
//            NSError.showErrorWithMessage(message: "Please, select schdule time that can be completed before 11:00 PM!".localized, viewController: self)
//            return
//        }
        
        CreateJob.shared().descriptionText = movingDescriptionTableViewCell.descriptionTextView.text
        let timeString = selectTimeTableViewCell.timeString
        
        let startDate = selectDateTableViewCell.selelectedDate.getDate
//        let startDate = Date(timeIntervalSince1970: TimeInterval(dates[userJobDetailTableViewCell.selectedIndexPath.item].dateStamp))
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        let twelveHourLocale = Locale(identifier: "en_US_POSIX")
        formatter.locale = twelveHourLocale
        formatter.timeZone = TimeZone(identifier: TimeZone.current.identifier)
        
        let dateString = formatter.string(from: startDate)

        formatter.dateFormat = "dd-MM-yyyy hh:mm a"
        let date = formatter.date(from: "\(dateString) \(timeString)")!
        
        
        if Date() > date {
            NSError.showErrorWithMessage(message: "Selected date and time should be in the future.".localized, viewController: self)
            return
        }
        
        CreateJob.shared().jobStartTime = date.timeIntervalSince1970
        CreateJob.shared().isJObDurationSure = !notSure 
        
        let suggestedMoversViewController = SuggestedMoversViewController()
        suggestedMoversViewController.isFromUserJobDetailVC = true
        suggestedMoversViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(suggestedMoversViewController, animated: true)
    
    
    }
    
    @objc func newMemberSelectionButtonTapped (_ sender: UIButton) {
        
        if newMemberTableViewCell.toggleSectionbutton.currentImage == #imageLiteral(resourceName: "arrow_down copy") {
            newMemberTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_up copy"), for: .normal)
            
            newMemberTableViewCell.tableViewHeightConstraint.constant = CGFloat(38 * membersFound.membersFound.count + 38)
            
        } else {
            newMemberTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
            newMemberTableViewCell.tableViewHeightConstraint.constant = 0
        }
        
        
        tableView.reloadData()
    }
    
    /*
    @objc func genderSelectionButtonTapped (_ sender: UIButton) {
        
        if subServiceTableViewCell.toggleSectionbutton.currentImage == #imageLiteral(resourceName: "arrow_down copy") {
            subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_up copy"), for: .normal)
            isFirstTimeLoad = true
        } else {
            subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
            isFirstTimeLoad = false
        }
        
        
        tableView.reloadData()
    }
    */
    @objc func addNewMemberButtonTapped (_ sender: UIButton) {
           
          let addNewMemberViewController = AddNewMemberViewController()
            isFromAddAndUpdateScreen = true
          addNewMemberViewController.addCustomBackButton(isLargeNavigation: true)
          self.navigationController?.pushViewController(addNewMemberViewController, animated: true)
    }
    /*
    @objc func maleFemaleSelectionButtonTapped (_ sender: UIButton) {
        
        if sender.tag == 1 {
            subServiceTableViewCell.titleLabel.text = "Male"
            CreateJob.shared().barberGender = 1
        } else if sender.tag == 2 {
            subServiceTableViewCell.titleLabel.text = "Female"
            CreateJob.shared().barberGender = 2
        } else {
            subServiceTableViewCell.titleLabel.text = "Both"
            CreateJob.shared().barberGender = 0
        }
        
        subServiceTableViewCell.titleView.backgroundColor = UIColor.buttonPrimary()
        subServiceTableViewCell.titleLabel.textColor = UIColor.white
        subServiceTableViewCell.titleView.borderColor = UIColor.buttonPrimary()
        
        subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
        isFirstTimeLoad = false
        tableView.reloadData()
    }
    */
    
    @objc func toggleDropdown(_ sender: UIButton) {

        guard let cell: NewMemberTableViewCell = sender.parentCell() else {
            return
        }

        if cell.toggleSectionbutton.currentImage == #imageLiteral(resourceName: "arrow_down copy") {
            cell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_up copy"), for: .normal)

            let rowsCount = cell.dropdownType == .members
                ? cell.dataSource.membersFound.count + 1
                : cell.simpleStringData.count

            cell.tableViewHeightConstraint.constant = CGFloat(38 * rowsCount)

        } else {
            cell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
            cell.tableViewHeightConstraint.constant = 0
        }

        tableView.reloadData()
    }


}

extension UserJobDetailViewController:UITableViewDelegate,UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 8
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.row {
        case 0:
            pleaseDescribeTextTableViewCell.selectionStyle = .none
            return pleaseDescribeTextTableViewCell
            
        case 1: // FACILITY TYPE

            facilityTypeCell.memberDelegate = self
            facilityTypeCell.selectionStyle = .none
            facilityTypeCell.delegate = self
            facilityTypeCell.simpleStringData = facilityFound
            facilityTypeCell.dropdownType = .facilityType
//            facilityTypeCell.titleLabel.text = "Facility Type"
            facilityTypeCell.tableView.reloadData()


            facilityTypeCell.toggleSectionbutton.addTarget(self,
                action: #selector(toggleDropdown(_:)), for: .touchUpInside)

            return facilityTypeCell


        case 2: // FACILITY SQ FT
            
            facilitySqFtCell.memberDelegate = self
            facilitySqFtCell.selectionStyle = .none
            facilitySqFtCell.delegate = self
            facilitySqFtCell.simpleStringData = selectFacilitySqFt
            facilitySqFtCell.dropdownType = .facilitySqFt
//            facilitySqFtCell.titleLabel.text = "Select Facility sq ft"
            facilitySqFtCell.tableView.reloadData()


            facilitySqFtCell.toggleSectionbutton.addTarget(self,
                action: #selector(toggleDropdown(_:)), for: .touchUpInside)

            return facilitySqFtCell
            
        case 3: // -> this section is optional if 'cleanerType == > 1' then need to show other wise hidden
            
            
            //let cell = NewMemberTableViewCell.cellForTableView(at: tableView, indexPath: indexPath)
            
            newMemberTableViewCell.memberDelegate = self
            
            newMemberTableViewCell.selectionStyle = .none
            newMemberTableViewCell.delegate = self
            newMemberTableViewCell.dataSource = membersFound
            newMemberTableViewCell.tableView.reloadData()
            
            newMemberTableViewCell.toggleSectionbutton.addTarget(self, action: #selector(newMemberSelectionButtonTapped), for: .touchUpInside)
            
            return newMemberTableViewCell
            
        case 4:  // -> this section is optional if 'cleanerType == > 1' then need to show other wise hidden
            addNewMemberTableViewCell.selectionStyle = .none
            addNewMemberTableViewCell.addNewMemberButton.addTarget(self, action: #selector(addNewMemberButtonTapped), for: .touchUpInside)
            
            return addNewMemberTableViewCell
        /*
        case 3:
            //var cell = tableView.register(SubServiceTableViewCell.self, indexPath: indexPath)
            
            //cell.selectServiceButton.tag = indexPath.section
            //cell.selectServiceButton.accessibilityValue = "\(indexPath.row)"
            
            subServiceTableViewCell.selectionStyle = .none
            subServiceTableViewCell.maleButton.tag = 1
            subServiceTableViewCell.femaleButton.tag = 2
            subServiceTableViewCell.bothButton.tag = 3
            
            subServiceTableViewCell.maleButton.accessibilityValue = "\(indexPath.row)"
            subServiceTableViewCell.femaleButton.accessibilityValue = "\(indexPath.row)"
            subServiceTableViewCell.bothButton.accessibilityValue = "\(indexPath.row)"
            
            if !isFirstTimeLoad {
                subServiceTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
                subServiceTableViewCell.maleButtonView.isHidden = true
                subServiceTableViewCell.femaleButtonView.isHidden = true
                subServiceTableViewCell.bothButtonView.isHidden = true
            } else {
                subServiceTableViewCell.maleButtonView.isHidden = false
                subServiceTableViewCell.femaleButtonView.isHidden = false
                subServiceTableViewCell.bothButtonView.isHidden = false
            }
            
            subServiceTableViewCell.maleButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped), for: .touchUpInside)
            subServiceTableViewCell.femaleButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped), for: .touchUpInside)
            subServiceTableViewCell.bothButton.addTarget(self, action: #selector(maleFemaleSelectionButtonTapped(_:)), for: .touchUpInside)
            
            subServiceTableViewCell.toggleSectionbutton.addTarget(self, action: #selector(genderSelectionButtonTapped), for: .touchUpInside)
            
            return subServiceTableViewCell
          */
        case 5:
            return movingDescriptionTableViewCell
        case 6:
            return selectDateTableViewCell
        case 7:
            return selectTimeTableViewCell
        default:
            return UITableViewCell()
        }
    }
}

extension  UserJobDetailViewController: JobDetailSelectDateTableViewCellDelegate {
    func todaySelected() {
        selectDateTableViewCell.selelectedDate = .today
        selectDateTableViewCell.reloadData()
    }
    
    func tomorrowSelcetd() {
        selectDateTableViewCell.selelectedDate = .tomorrow
        selectDateTableViewCell.reloadData()
    }
    
    func customDateSelected() {
        
        
        let calendarViewController = CalendarViewController(nibName: "CalendarViewController", bundle: nil)
        
        calendarViewController.modalPresentationStyle = .overCurrentContext
        calendarViewController.delegate = self
        calendarViewController.selectedDate = selectDateTableViewCell.selelectedDate.getDate
        self.present(calendarViewController, animated: false, completion: nil)
        
        
//        let datePicker = DatePickerViewController(nibName: "DatePickerViewController", bundle: nil)
//        datePicker.selectedDate = selectDateTableViewCell.selelectedDate.getDate
//        datePicker.title = "Select Date"
//        datePicker.success = { (date) in
//            // Here we need a calendar
//            self.selectDateTableViewCell.selelectedDate = .customDate(date: date)
//            self.selectDateTableViewCell.reloadData()
//        }
//
//        self.present(datePicker, animated: true, completion: nil)
    }
    
}

//extension  UserJobDetailViewController: UserJobDetailTableViewCellDelegate {
//
//    func didSelectedItemAt(indexPath: IndexPath) {
//        if indexPath.item < 0 {
//            return
//        }
//
//        rulerTableViewCell.calculateTime(selectedDate: dates[indexPath.item].date)
//        rulerTableViewCell.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .centeredHorizontally, animated: true)
//    }
//}

extension UserJobDetailViewController: VTUITextViewDelegate {
    
    func textDidChange(textView: VTUITextView) {
        movingDescriptionTableViewCell.textCountLabel.text = "\(movingDescriptionTableViewCell.descriptionTextView.text.count)/200"
    }
}

extension UserJobDetailViewController: CalendarCallBack {
    
    func didSelectDate(date: Date) {
        
        selectDateTableViewCell.selelectedDate = .customDate(date: date)
        self.selectDateTableViewCell.reloadData()
    }
    
}


//extension UserJobDetailViewController: memberTableViewCellDelegate {
//    func memberCellTapped(id: String, name: String) {
//        
//        newMemberTableViewCell.titleLabel.text = name
//        newMemberTableViewCell.titleView.backgroundColor = UIColor.buttonPrimary()
//        newMemberTableViewCell.titleLabel.textColor = UIColor.white
//        newMemberTableViewCell.titleView.borderColor = UIColor.buttonPrimary()
//        newMemberTableViewCell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
//        newMemberTableViewCell.tableViewHeightConstraint.constant = 0
//        tableView.reloadData()
//        
//    }
//}

extension UserJobDetailViewController: memberTableViewCellDelegate {
    func memberCellTapped(cell: NewMemberTableViewCell, id: String, name: String) {
        // Update the correct cell
        cell.titleLabel.text = name
        cell.titleView.backgroundColor = UIColor.buttonPrimary()
        cell.titleLabel.textColor = UIColor.white
        cell.titleView.borderColor = UIColor.buttonPrimary()
        cell.toggleSectionbutton.setImage(#imageLiteral(resourceName: "arrow_down copy"), for: .normal)
        cell.tableViewHeightConstraint.constant = 0

        // If it's a member selection, also update CreateJob.shared
        if cell.dropdownType == .members {
            CreateJob.shared().memberId = id
        }else if cell.dropdownType == .facilityType {
            CreateJob.shared().facilityTypeId = id
        }else {
            CreateJob.shared().facilitySqFtId = id
        }

        tableView.reloadData()
    }
}

extension UserJobDetailViewController: EditMemberTableViewCellDelegate {
    func editMamberButtonTapped(_ sender: UIButton) {
        
        let addNewMemberViewController = AddNewMemberViewController()
        
        addNewMemberViewController.isUpdating = true
        
        addNewMemberViewController.memberId = membersFound.membersFound[sender.tag].id
        addNewMemberViewController.firstName = membersFound.membersFound[sender.tag].memberFirstName
        addNewMemberViewController.lastName = membersFound.membersFound[sender.tag].memberLastName
        addNewMemberViewController.age = membersFound.membersFound[sender.tag].memberAge
        addNewMemberViewController.relation = membersFound.membersFound[sender.tag].memberRelation
        addNewMemberViewController.health = membersFound.membersFound[sender.tag].memberHealth
        
        addNewMemberViewController.addCustomBackButton(isLargeNavigation: true)
        self.navigationController?.pushViewController(addNewMemberViewController, animated: true)
    }
    
    
    
    
}
