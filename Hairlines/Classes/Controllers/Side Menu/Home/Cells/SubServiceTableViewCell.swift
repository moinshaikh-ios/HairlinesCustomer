//
//  SubServiceTableViewCell.swift
//  motchknbook
//
//  Created by Zeshan on 16/07/2019.
//  Copyright © 2019 MobInspire. All rights reserved.
//

import UIKit

class SubServiceTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var toggleSectionbutton: UIButton!
    
    @IBOutlet weak var maleButtonView: UIView!
    @IBOutlet weak var maleButton: UIButton!
    
    @IBOutlet weak var femaleButtonView: UIView!
    @IBOutlet weak var femaleButton: UIButton!
    
    @IBOutlet weak var bothButtonView: UIView!
    @IBOutlet weak var bothButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    
    class func instanceFromNib() -> SubServiceTableViewCell {
        return  UINib(nibName: "SubServiceTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! SubServiceTableViewCell
    }
    
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> SubServiceTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kSubServiceTableViewCell"
        tableView.register(UINib(nibName: "SubServiceTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! SubServiceTableViewCell
        return cell
    }
    
    
    
    
}
