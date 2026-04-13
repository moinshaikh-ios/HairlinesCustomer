//
//  ServiceTypeTableViewCell.swift
//  Hairlines
//
//  Created by Akbar Khan on 18/09/2020.
//  Copyright © 2020 HareCut. All rights reserved.
//

import UIKit

class ServiceTypeTableViewCell: UITableViewCell {

    
    
    @IBOutlet weak var serviceTitleLabel : UILabel!
    @IBOutlet weak var serviceDetailLabel : UILabel!
    @IBOutlet weak var cardView: UIView!
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        //mainView.roundCorners(uiViewCorners: .bottom, radius: 6)
        //cardView.applyGradient(withColours: [#colorLiteral(red: 0.3137254902, green: 0.3607843137, blue: 0.6078431373, alpha: 1) , UIColor.buttonPrimary()], gradientOrientation: .horizontal)
        
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    class func cellForTableView(tableView: UITableView, atIndexPath indexPath: IndexPath) -> ServiceTypeTableViewCell {
        let kServiceTypeTableViewCellIdentifier = "kServiceTypeTableViewCellIdentifier"
        tableView.register(UINib(nibName: "ServiceTypeTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kServiceTypeTableViewCellIdentifier)

        let cell = tableView.dequeueReusableCell(withIdentifier: kServiceTypeTableViewCellIdentifier, for: indexPath) as! ServiceTypeTableViewCell

        return cell
    }
    
}
