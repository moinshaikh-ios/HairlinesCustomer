//
//  PromoCodeTableViewCell.swift
//  My Groser
//
//  Created by Huzaifa on 17/04/2019.
//  Copyright © 2019 MobInspire. All rights reserved.
//

import UIKit
import AWSS3


protocol PromoCodeTableViewCellDelegate {
    func didTappedUseCodeButton(cell: PromoCodesTableViewCell)
}

class PromoCodesTableViewCell: UITableViewCell {

    @IBOutlet weak var promoDetailsView: UIView!
    @IBOutlet weak var promoImageView: UIImageView!
    @IBOutlet weak var promoNameLabel: UILabel!
    @IBOutlet weak var promoDescriptionLabel: UILabel!
    
    @IBOutlet weak var promoCodeLabel: UILabel!
    @IBOutlet weak var promoCodeValueLabel: UILabel!
    @IBOutlet weak var expiryDateLabel: UILabel!
    @IBOutlet weak var statusView: VTUIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var useCodeButton: UIButton!
    
    var localizable = [String: String]()
    var dateFormatter = DateFormatter()
    
    var delegate: PromoCodeTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        //promoImageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        
        //promoImageView.roundCorners(uiViewCorners: .top, radius: 7.0)
        promoImageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        promoDetailsView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        //promoImageView.clipsToBounds = true
        promoDetailsView.clipsToBounds = true
        promoImageView.layer.cornerRadius = 7
        promoDetailsView.layer.cornerRadius = 3
        dateFormatter.dateFormat = "MMM d, yyyy"
        promoDetailsView.borderColor = #colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 1)
        
        promoDetailsView.borderWidth = 1
        //useCodeButton.clipsToBounds = true
        //useCodeButton.layer.cornerRadius = 4
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func getDateFromatted(dateOfBirth:String) -> TimeInterval {
        let formattor = DateFormatter()
        formattor.dateFormat = "MM/d/yyyy"
        let date = formattor.date(from: dateOfBirth)
        let unix = date?.timeIntervalSince1970 ?? 0.0
        return unix
    }
    
    func configureCell(data: PromoCode) {
        
        
        
        
        
        DispatchQueue.main.async {[weak self] in
            
           
            self?.promoNameLabel.text = data.promoCodeName
            self?.promoDescriptionLabel.text = data.promoText
        
            let secturedURL = AWSService().getPreSignedURL(S3DownloadKeyName: data.promoImage.replacingOccurrences(of: kS3Prefix, with: ""))
            
            
            
            if let url = URL(string: secturedURL) {
                
                
                self?.promoImageView.setImage(withUrl: url, andPlaceholder: #imageLiteral(resourceName: "img_placeholder"))
                
                
            } else {
                self?.promoImageView.image = #imageLiteral(resourceName: "img_placeholder")
            }
            
            
            
            self?.promoCodeLabel.text = "Promo Code:"
            
            self?.promoCodeValueLabel.text = data.code
            self?.expiryDateLabel.text = "Expires on \(data.expiryDate.timeStringFromUnixTime(dateFormatter: self!.dateFormatter))"
            self?.useCodeButton.setTitle(data.code, for: .normal)
            
            self?.useCodeButton.isHidden = true
            
            /*
             if data.isExpired != "Active" {
             self?.statusView.backgroundColor = #colorLiteral(red: 0.6196078431, green: 0.6196078431, blue: 0.6196078431, alpha: 1)
             self?.statusLabel.text = "Expired"//data.isExpired
             
             } else {
             
             if data.isAdded {
             self?.statusLabel.text = "Consumed" //data.isAdded
             self?.statusView.backgroundColor = #colorLiteral(red: 0.6235294118, green: 0.6235294118, blue: 0.6235294118, alpha: 1)
             }
             //                else if let selectedPromo = User.shared.selectedPromoCode {
             //
             //                    if selectedPromo.id == data.id {
             //                        self?.statusLabel.text = self?.localizable[Localization.LocalizablePromoCode.statusApplied] ?? ""
             //                        self?.statusView.backgroundColor = UIColor.buttonBackgroundColor()
             //
             //                    } else {
             //                        self?.statusLabel.text = self?.localizable[Localization.LocalizablePromoCode.statusNew] ?? ""
             //                        self?.useCodeButton.isHidden = false
             //                        self?.statusView.backgroundColor = UIColor.discountBgColor()
             //                    }
             //
             //                }
             else {
             self?.statusLabel.text = "New" //data.isAdded
             self?.useCodeButton.isHidden = false
             self?.statusView.backgroundColor = #colorLiteral(red: 0.8980392157, green: 0.7137254902, blue: 0.3215686275, alpha: 1) //UIColor.discountBgColor()
             }
             }
             
             if (data.isAdded || data.isExpired != "Active") {
             self?.useCodeButton.isHidden = true
             } else {
             self?.useCodeButton.isHidden = false
             }
             
             
             
             if data.startDate > timeInterval && data.expiryDate < timeInterval {
             self?.useCodeButton.isHidden = true
             } else {
             self?.useCodeButton.isHidden = false
             }
             
             
             */
            let timeInterval = Date().timeIntervalSince1970
            //let isExpired = data.expiryDate <= timeInterval
            //let canUse = data.startDate < timeInterval && data.expiryDate > timeInterval
            
            if data.isExpired {
                self?.statusLabel.text = "Expired"//data.isExpired
                self?.useCodeButton.isHidden = true
                self?.statusView.backgroundColor = #colorLiteral(red: 0.6196078431, green: 0.6196078431, blue: 0.6196078431, alpha: 1)
                
            }
            else {
                self?.statusLabel.text = "New" //data.isAdded
                self?.useCodeButton.isHidden = false
                self?.statusView.backgroundColor = #colorLiteral(red: 0.8980392157, green: 0.7137254902, blue: 0.3215686275, alpha: 1) //UIColor.discountBgColor()
            }
            
            if data.canUse {
                self?.useCodeButton.isHidden = false
            } else {
                self?.useCodeButton.isHidden = true
            }
            
            
            
            //usepromocode se value aaye gi, k use huwa he ya nhi
            //isPromoApplied
            if (data.isPromoApplied) {
                self?.useCodeButton.isUserInteractionEnabled = false
                self?.useCodeButton.setTitle("Applied", for: .normal)
            } else {
                self?.useCodeButton.isUserInteractionEnabled = true
                self?.useCodeButton.setTitle("Use Code", for: .normal)
            }
        }
    }
    
    @IBAction func useCodeButtonTapped(_ sender: Any) {
        delegate?.didTappedUseCodeButton(cell: self)
    }
    
}
