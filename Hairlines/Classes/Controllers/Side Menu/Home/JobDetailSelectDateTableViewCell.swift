//
//  JobDetailSelectDateTableViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 16/12/2019.
//  Copyright © 2019 HareCut. All rights reserved.
//

import UIKit

enum JobDetailSelectDate {
    
    case today
    case tomorrow
    case customDate(date: Date?)
    
    var getDate: Date {
        let today = Date()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        switch self {
        case .today:
            return today
        case .tomorrow:
            return tomorrow
        case .customDate(let date):
            return date ?? Date()
        }
    }
}

protocol JobDetailSelectDateTableViewCellDelegate {
    func todaySelected()
    func tomorrowSelcetd()
    func customDateSelected()
}

class JobDetailSelectDateTableViewCell: UITableViewCell {

    var selelectedDate = JobDetailSelectDate.today
    
    var delegate: JobDetailSelectDateTableViewCellDelegate?
    
    @IBOutlet var allLabels: [UILabel]!
    
    @IBOutlet weak var todayLabel: UILabel!
    @IBOutlet weak var tomorrowLabel: UILabel!
    @IBOutlet weak var selectDateLabel: UILabel!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        for label in allLabels {
            label.cornerRadius = 2
            label.borderWidth = 1
        }
        
        todayLabel.addTapGesture(target: self, action: #selector(todayTapped))
        tomorrowLabel.addTapGesture(target: self, action: #selector(tommorowTapped))
        selectDateLabel.addTapGesture(target: self, action: #selector(selectDateTapped))
        
        reloadData()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func reloadData()  {
    
        for label in allLabels {
            label.textColor = UIColor.descriptionTextLight()
            label.borderColor = UIColor.descriptionTextLight()
            label.backgroundColor = .clear
            selectDateLabel.text = "Select Date"
        }
        
        switch selelectedDate {
        case .today:
            //////////
            let weekDay = Date().getDayOfWeekFC() ?? 0
            CreateJob.shared().weekDay = weekDay - 1
            
            CreateJob.shared().bookingType = 0
            
            //////////
            todayLabel.textColor = UIColor.white
            todayLabel.borderColor = UIColor.clear
            todayLabel.backgroundColor = UIColor.buttonPrimary()
        case .tomorrow:
            //////////
            CreateJob.shared().weekDay = Date().getDayOfWeekFC() ?? 0
            
            CreateJob.shared().bookingType = 1
            //////////
            tomorrowLabel.textColor = UIColor.white
            tomorrowLabel.borderColor = UIColor.clear
            tomorrowLabel.backgroundColor = UIColor.buttonPrimary()
        case .customDate(let date):
            selectDateLabel.textColor = UIColor.white
            selectDateLabel.borderColor = UIColor.clear
            selectDateLabel.backgroundColor = UIColor.buttonPrimary()
            //////////
            let weekDay = date?.getDayOfWeekFC() ?? 0
            CreateJob.shared().weekDay = weekDay - 1
            CreateJob.shared().bookingType = 1
            //////////
            selectDateLabel.text = date?.toStringddMMyyy()
        }
        
    }
    
    
    @objc func todayTapped() {
        self.delegate?.todaySelected()
    }
    
    @objc func tommorowTapped() {
        self.delegate?.tomorrowSelcetd()
    }
    
    @objc func selectDateTapped() {
        self.delegate?.customDateSelected()
    }
    
    
    class func instanceFromNib() -> JobDetailSelectDateTableViewCell {
        return  UINib(nibName: "JobDetailSelectDateTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobDetailSelectDateTableViewCell
    }
    
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> JobDetailSelectDateTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kJobDetailSelectDateTableViewCell"
        tableView.register(UINib(nibName: "JobDetailSelectDateTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! JobDetailSelectDateTableViewCell
        return cell
    }
}
