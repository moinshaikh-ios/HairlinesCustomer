//
//  CategoryTitleView.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 11/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

protocol CategoryTitleViewDelegate {
    func titleViewDidTapped()
}

class CategoryTitleView: UIView {
    
    // Mark : - Variables & Constants
    
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    
//    var title = ""
//    var detail = ""
//    var delegate:CategoryTitleViewDelegate?
    
    class func instanceFromNib() -> CategoryTitleView {
        return UINib(nibName: "CategoryTitleView", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! CategoryTitleView
    }
    
    override var intrinsicContentSize: CGSize {
        return UIView.layoutFittingExpandedSize
    }
    
    func setupTitleView() {
//        let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
//        containerView.addGestureRecognizer(tap)
//        titleLabel?.text = self.title
//        detailLabel?.text = self.detail
//        self.isUserInteractionEnabled = true
    }
    
    // function which is triggered when handleTap is called
    @objc func handleTap(_ sender: UITapGestureRecognizer) {
//        delegate?.titleViewDidTapped()
    }
}

