//
//  PickupSectionTableViewCell.swift
//  B4 Driver
//
//  Created by Huzaifa on 9/27/18.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

class PickupSectionTableViewCell: UITableViewCell {

    @IBOutlet weak var pickupView: UIView!
    @IBOutlet weak var pickupLabel: UILabel!
    @IBOutlet weak var sourceIconImageView: UIImageView!
    @IBOutlet weak var locationIndexView: UIView!
    @IBOutlet weak var locationIndexLabel: UILabel!
    @IBOutlet weak var confirmationTimeLabel: UILabel!
    @IBOutlet weak var tickImageView: UIImageView!
    @IBOutlet weak var pickDropTimeLabel: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> PickupSectionTableViewCell {
        let kPickupSectionTableViewCellIdentifier = "kPickupSectionTableViewCellIdentifier"
        tableView.register(UINib(nibName: "PickupSectionTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kPickupSectionTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kPickupSectionTableViewCellIdentifier) as! PickupSectionTableViewCell
        return cell
    }
    
    func configureCell(cellType: String, text: String ,locationIndex: String) {
        
        if cellType == "Start" {
            locationIndexView.isHidden = true
            sourceIconImageView.isHidden = false
            pickupLabel.text = text
            pickupView.backgroundColor = UIColor.descriptionTextLight()
            
        } else if cellType == "Cancel"{
            locationIndexView.isHidden = false
            sourceIconImageView.isHidden = true
            pickupLabel.text = text
            locationIndexLabel.text = locationIndex
            pickupView.backgroundColor = #colorLiteral(red: 1, green: 0.5490196078, blue: 0, alpha: 1)
            locationIndexView.backgroundColor = #colorLiteral(red: 0.8980392157, green: 0.7137254902, blue: 0.3215686275, alpha: 1)
            
        } else {
            locationIndexView.isHidden = false
            sourceIconImageView.isHidden = true
            pickupLabel.text = text
            locationIndexLabel.text = locationIndex
            pickupView.backgroundColor = UIColor.buttonPrimary()
            locationIndexView.backgroundColor = #colorLiteral(red: 0.8980392157, green: 0.7137254902, blue: 0.3215686275, alpha: 1)
        }
    }
}
