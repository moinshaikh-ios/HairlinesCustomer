//
//  SelfSizedTableView.swift
//  TaxiTaxi
//
//  Created by Umair Afzal on 12/06/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import Foundation
import UIKit

final class SelfSizedTableView: UITableView {
    var maxHeight: CGFloat = UIScreen.main.bounds.size.height
    
    override var contentSize:CGSize {
        didSet {
            invalidateIntrinsicContentSize()
        }
    }
    
    override func reloadData() {
        super.reloadData()
        self.invalidateIntrinsicContentSize()
        self.layoutIfNeeded()
    }
    
    override var intrinsicContentSize: CGSize {
        layoutIfNeeded()
        let height = min(contentSize.height, maxHeight)
        return CGSize(width: UIView.noIntrinsicMetric, height: height)
    }
}
