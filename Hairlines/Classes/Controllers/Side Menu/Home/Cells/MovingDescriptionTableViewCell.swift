//
//  MovingDescriptionTableViewCell.swift
//  MovebigUser
//
//  Created by Zeshan Ahmad on 25/02/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class MovingDescriptionTableViewCell: UITableViewCell {

    //MARKS:- Variables & Constants
    @IBOutlet weak var descriptionTextView: VTUITextView!
    @IBOutlet weak var textCountLabel: UILabel!
    
    //MARKS:- UITableViewCell Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> MovingDescriptionTableViewCell {
        return  UINib(nibName: "MovingDescriptionTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! MovingDescriptionTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> MovingDescriptionTableViewCell {
        let kLineItemTableViewCellIdentifier = "kMovingDescriptionTableViewCellIdentifier"
        tableView.register(UINib(nibName: "MovingDescriptionTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kLineItemTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kLineItemTableViewCellIdentifier) as! MovingDescriptionTableViewCell
        return cell
    }
}

