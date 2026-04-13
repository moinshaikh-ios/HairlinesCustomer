//
//  MovingDescriptionTableViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 25/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class JobInstructionTableViewCell: UITableViewCell {

    //MARKS:- Variables & Constants
    @IBOutlet weak var descriptionTextView: VTUITextView!
    @IBOutlet weak var texCountlabel: UILabel!
    
    //MARKS:- UITableViewCell Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> JobInstructionTableViewCell {
        return UINib(nibName: "JobInstructionTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobInstructionTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> JobInstructionTableViewCell {
        let kLineItemTableViewCellIdentifier = "kMovingDescriptionTableViewCellIdentifier"
        tableView.register(UINib(nibName: "JobInstructionTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier) as! JobInstructionTableViewCell
        return cell
    }
}
