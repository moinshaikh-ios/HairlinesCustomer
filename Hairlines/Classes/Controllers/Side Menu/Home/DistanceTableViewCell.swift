//
//  DistanceTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 28/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import MultiSlider

class DistanceTableViewCell: UITableViewCell {
    
    @IBOutlet weak var distanceSlider: UISlider!
    @IBOutlet weak var distanceLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        DispatchQueue.main.async {
            self.distanceSlider.setThumbImage(UIImage(named: "slider_thumb"), for: .normal)
        }
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    class func instanceFromNib() -> DistanceTableViewCell {
        return  UINib(nibName: "DistanceTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! DistanceTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> DistanceTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kDistanceTableViewCell"
        tableView.register(UINib(nibName: "DistanceTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! DistanceTableViewCell
        return cell
    }
    
    @IBAction func distanceSlider(_ sender: UISlider) {
        User.shared.filters.distance.selectedMaxDistance = Int(sender.value)
        CreateJob.shared().distance = Int(sender.value)
        //self.distanceLabel.text = "Up to " +  (Int(sender.value) <= 1 ? "1 km away" : "\(Int(sender.value)) km away")
        self.distanceLabel.text = "\(Int(sender.value)) Mi"
    }
    
}
