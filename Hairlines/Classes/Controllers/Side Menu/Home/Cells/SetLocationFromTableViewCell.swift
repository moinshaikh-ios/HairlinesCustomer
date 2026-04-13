//
//  SetLocationFromTableViewCell.swift
//  Boon4Screens
//
//  Created by Umair Afzal on 23/09/2018.
//  Copyright © 2018 Umair Afzal. All rights reserved.
//

import UIKit

class SetLocationFromTableViewCell: UITableViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var bottomLineView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func cellForTableView(tableView: UITableView) -> SetLocationFromTableViewCell {
        let kSetLocationFromTableViewCellIdentifier = "kSetLocationFromTableViewCellIdentifier"
        tableView.register(UINib(nibName: "SetLocationFromTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kSetLocationFromTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kSetLocationFromTableViewCellIdentifier) as! SetLocationFromTableViewCell
        return cell
    }
}
