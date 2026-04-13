//
//  PleaseDescribeTextTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 23/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

class PleaseDescribeTextTableViewCell: UITableViewCell {

        
        override func awakeFromNib() {
            super.awakeFromNib()
            
        }
        
        override func setSelected(_ selected: Bool, animated: Bool) {
            super.setSelected(selected, animated: animated)
            
            // Configure the view for the selected state
        }
        
        
        class func instanceFromNib() -> PleaseDescribeTextTableViewCell {
            return  UINib(nibName: "PleaseDescribeTextTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! PleaseDescribeTextTableViewCell
        }
        
        
        class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> PleaseDescribeTextTableViewCell {
            let kJobDetailSelectDateTableViewCellIdentifier = "kPleaseDescribeTextTableViewCell"
            tableView.register(UINib(nibName: "PleaseDescribeTextTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
            let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! PleaseDescribeTextTableViewCell
            return cell
        }
        
        
        
        
    }

