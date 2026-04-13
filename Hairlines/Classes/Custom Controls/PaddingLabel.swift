//
//  PaddingLabel.swift
//  MobiMover
//
//  Created by Zeshan on 09/03/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import Foundation
import UIKit

class PaddingLabel: UILabel {
    
    var topInset: CGFloat = 0.0
    var bottomInset: CGFloat = 0.0
    var leftInset: CGFloat = 7.0
    var rightInset: CGFloat = 7.0
    
    override func drawText(in rect: CGRect) {
        //        let insets = UIEdgeInsets.init(top: topInset, left: leftInset, bottom: bottomInset, right: rightInset)
        super.drawText(in: rect.insetBy(dx: 7, dy: 0))
        //        super.drawText(in: rect.inset(by: insets)) // swift 4.2
    }
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + leftInset + rightInset,
                      height: size.height + topInset + bottomInset)
    }
}
