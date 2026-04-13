//
//  AppointmentLocationCellTableViewCell.swift
//  GetTighenUp
//
//  Created by Zeshan Ahmad on 17/07/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class AppointmentLocationCellTableViewCell: UITableViewCell {

    @IBOutlet weak var atYourLocation: UIButton!
    @IBOutlet weak var atSpLocation: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    class func instanceFromNib() -> AppointmentLocationCellTableViewCell {
        return  UINib(nibName: "AppointmentLocationCellTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! AppointmentLocationCellTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> AppointmentLocationCellTableViewCell {
        let kAppointmentLocationCellTableViewCellIdentifier = "kAppointmentLocationCellTableViewCellIdentifier"
        tableView.register(UINib(nibName: "AppointmentLocationCellTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kAppointmentLocationCellTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kAppointmentLocationCellTableViewCellIdentifier) as! AppointmentLocationCellTableViewCell
        return cell
    }
}
