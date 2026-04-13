//
//  RatingTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 28/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit
import MultiSlider

class RatingTableViewCell: UITableViewCell {

    @IBOutlet weak var ageTextLabel: UILabel!
    @IBOutlet weak var ageRangeLabel: UILabel!
    @IBOutlet weak var rangeSliderSlider: MultiSlider!
    var isDistance = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        rangeSliderSlider.addTarget(self, action: #selector(sliderChanged(slider:)), for: .valueChanged) // continuous changes
        // Initialization code
        rangeSliderSlider.keepsDistanceBetweenThumbs = true
        rangeSliderSlider.distanceBetweenThumbs = 0.5
        ageRangeLabel.isHidden = true
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @objc func sliderChanged(slider: MultiSlider) {
        self.ageRangeLabel.text = "\(Double(slider.value[0])).\(Double(slider.value[1]))"
        User.shared.filters.age.selectedMinAge = Double(slider.value[0])
        User.shared.filters.age.selectedMaxAge = Double(slider.value[1])
        CreateJob.shared().minRating = Double(slider.value[0])
        CreateJob.shared().maxRating = Double(slider.value[1])
        
        slider.valueLabelPosition = .top // .notAnAttribute = don't show labels
    }
    
    class func instanceFromNib() -> RatingTableViewCell {
        return  UINib(nibName: "RatingTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! RatingTableViewCell
    }
    
    class func cellForTableView(at tableView: UITableView,indexPath: IndexPath) -> RatingTableViewCell {
        let kJobDetailSelectDateTableViewCellIdentifier = "kRatingTableViewCell"
        tableView.register(UINib(nibName: "RatingTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kJobDetailSelectDateTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kJobDetailSelectDateTableViewCellIdentifier) as! RatingTableViewCell
        return cell
    }
    
}
