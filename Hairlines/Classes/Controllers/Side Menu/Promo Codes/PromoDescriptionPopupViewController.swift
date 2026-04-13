//
//  PromoDescriptionPopupViewController.swift
//  Hairlines
//
//  Created by Zeshan on 26/08/2022.
//  Copyright © 2022 HareCut. All rights reserved.
//

import UIKit
import ObjectMapper

class PromoDescriptionPopupViewController: UIViewController {
    
    var dataSource = Mapper<PromoCode>().map(JSONObject: nil)
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var promoNameLabel: UILabel!
    
    @IBOutlet weak var expiryDateLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        descriptionLabel.text = dataSource?.promoText
        promoNameLabel.text = "Promo: \(dataSource?.promoCodeName ?? "")"
        let formattor = DateFormatter()
        formattor.dateFormat = "MMM d, yyyy"
        expiryDateLabel.text = "Expiry Date: " +  (dataSource?.expiryDate.timeStringFromUnixTime(dateFormatter: formattor) ?? "")
        self.dismissOnTap()
        // Do any additional setup after loading the view.
    }

    @IBAction func dismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
