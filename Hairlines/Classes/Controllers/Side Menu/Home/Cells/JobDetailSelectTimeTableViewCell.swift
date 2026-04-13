//
//  JobDetailSelectTimeTableViewCell.swift
//  GetTighenUp
//
//  Created by Razi Tiwana on 16/12/2019.
//  Copyright © 2019 HareCut. All rights reserved.
//

import UIKit

class JobDetailSelectTimeTableViewCell: UITableViewCell {

    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var hoursLabel: UILabel!
    @IBOutlet weak var minutesLabel: UILabel!
    @IBOutlet weak var amLabel: UILabel!
    @IBOutlet weak var pmLabel: UILabel!
    
    let dateFormatter = DateFormatter()
    let date = Date()
    
    var selectedhour = 12 {
        didSet {
            reloadData()
        }
    }
    
    var selectedMinutes = 0 {
        didSet {
            reloadData()
        }
    }
    
    var isPM = false  {
        didSet {
            reloadData()
        }
    }

    var timeString: String {
        let meridiemString = isPM ? "pm" : "am"
        return String(format: "%02d %02d \(meridiemString)", selectedhour, selectedMinutes)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        showCurrentTime()
    }
    
    class func instanceFromNib() -> JobDetailSelectTimeTableViewCell {
        return  UINib(nibName: "JobDetailSelectTimeTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobDetailSelectTimeTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> JobDetailSelectTimeTableViewCell {
        let kJobDetailSelectTimeTableViewCellIdentifier = "kJobDetailSelectTimeTableViewCell"
        tableView.register(UINib(nibName: "JobDetailSelectTimeTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectTimeTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectTimeTableViewCellIdentifier) as! JobDetailSelectTimeTableViewCell
        return cell
    }
    
    private func showCurrentTime() {
        dateFormatter.dateFormat = "hh:mm:a"
        dateFormatter.locale = Locale.current
        dateFormatter.timeZone = TimeZone(identifier: TimeZone.current.identifier)
        let currentDate = dateFormatter.string(from: date)
        let splitDate = currentDate.split(separator: ":")
        selectedhour = Int(splitDate[0]) ?? 12
        selectedMinutes = Int(splitDate[1]) ?? 0
        isPM = splitDate[2] == "PM" ? true : false
    }
    
    func reloadData() {
        hoursLabel.text =  String(format: "%02d h", selectedhour)
        minutesLabel.text =  String(format: "%02d m", selectedMinutes)
        amLabel.textColor = !isPM ? UIColor.buttonPrimary() : UIColor.descriptionTextLight()
        pmLabel.textColor = isPM ? UIColor.buttonPrimary() : UIColor.descriptionTextLight()
    }
    
    // MARK - Actions
    
    @IBAction func addhourAction(_ sender: Any) {
        selectedhour = (selectedhour + 1) % 12
        
        if selectedhour == 0 {
            selectedhour = 12
        }
    }
    
    @IBAction func subtracthourAction(_ sender: Any) {
        if selectedhour == 1 {
            selectedhour = 12
        } else {
            selectedhour = selectedhour - 1
        }
    }
    
    @IBAction func addminuteAction(_ sender: Any) {
        selectedMinutes = (selectedMinutes + 1) % 60
    }
    
    @IBAction func subtractMinuteAction(_ sender: Any) {
        
        if selectedMinutes == 0 {
            selectedMinutes = 59
        } else {
            selectedMinutes = selectedMinutes - 1
        }
    }
    
    @IBAction func amAction(_ sender: Any) {
         isPM = false
    }
    
    @IBAction func pmAction(_ sender: Any) {
        isPM = true
    }
    
}
