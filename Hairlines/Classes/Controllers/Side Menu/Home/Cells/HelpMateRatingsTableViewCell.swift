//
//  HelpMateRatingsTableViewCell.swift
//  Help Connect
//
//  Created by Umair Afzal on 08/12/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import UIKit
import Cosmos

class HelpMateRatingsTableViewCell: UITableViewCell {

    // MARK: - Variables & Constants

    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var profileImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.selectionStyle = .none
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> HelpMateRatingsTableViewCell {
        let kHelpMateRatingsTableViewCellIdentifier = "kHelpMateRatingsTableViewCellIdentifier"
        tableView.register(UINib(nibName: "HelpMateRatingsTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kHelpMateRatingsTableViewCellIdentifier)

        let cell = tableView.dequeueReusableCell(withIdentifier: kHelpMateRatingsTableViewCellIdentifier, for: indexPath) as! HelpMateRatingsTableViewCell

        return cell
    }
}
