//
//  AddNewMemberTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 23/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

class AddNewMemberTableViewCell: UITableViewCell {

    @IBOutlet weak var addNewMemberButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    
    class func instanceFromNib() -> AddNewMemberTableViewCell {
        return  UINib(nibName: "AddNewMemberTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! AddNewMemberTableViewCell
    }
    
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> AddNewMemberTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kAddNewMemberTableViewCell"
        tableView.register(UINib(nibName: "AddNewMemberTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! AddNewMemberTableViewCell
        return cell
    }
}
