//
//  MemberListTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 23/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

class MemberListTableViewCell: UITableViewCell {

    @IBOutlet weak var memberEditButton: UIButton!
    
    @IBOutlet weak var titleLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> MemberListTableViewCell {
               return  UINib(nibName: "MemberListTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! MemberListTableViewCell
           }
           
           
           class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> MemberListTableViewCell {
               let kJobDetailSelectDateTableViewCellIdentifier = "kMemberListTableViewCell"
               tableView.register(UINib(nibName: "MemberListTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
               let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! MemberListTableViewCell
               return cell
           }
    
}
