//
//  JobDetailsBottomTableViewCell.swift
//  Boon4
//
//  Created by Mac on 03/10/2018.
//  Copyright © 2018 UmairAFzal. All rights reserved.
//

import UIKit

class JobDetailsBottomTableViewCell: UITableViewCell {

    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var postJobButton: UIButton!

    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> JobDetailsBottomTableViewCell {
        return UINib(nibName: "JobDetailsBottomTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! JobDetailsBottomTableViewCell
    }
    
    class func cellForTableView(tableView: UITableView) -> JobDetailsBottomTableViewCell {
        let kJobDetailsBottomTableViewCellIdentifier = "kJobDetailsBottomTableViewCellIdentifier"
        tableView.register(UINib(nibName: "JobDetailsBottomTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailsBottomTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailsBottomTableViewCellIdentifier) as! JobDetailsBottomTableViewCell
        return cell
    }
}
