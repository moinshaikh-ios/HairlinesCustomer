//
//  CategoryTitleView.swift
//  Runnahs
//
//  Created by Zeeshan@MobInspire on 11/05/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit

protocol OldCategoryTitleViewDelegate {
    func titleViewDidTapped()
}

class OldCategoryTitleView: UIView {
    
    // Mark : - Variables & Constants
    @IBOutlet weak var titleTopConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabelText: UILabel!
    @IBOutlet weak var arrowDownImageView: UIImageView!
    @IBOutlet weak var detailTextLabel: UILabel!
    
    var title = ""
    var detail = ""
    var delegate:OldCategoryTitleViewDelegate?
    
    class func instanceFromNib() -> OldCategoryTitleView {
        return UINib(nibName: "OldCategoryTitleView", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! OldCategoryTitleView
    }
    
    override var intrinsicContentSize: CGSize {
        return UIView.layoutFittingExpandedSize
    }
    
    func setupTitleView() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        containerView.addGestureRecognizer(tap)
        titleLabelText?.text = self.title
        detailTextLabel?.text = self.detail
        
    }
    
    // function which is triggered when handleTap is called
    @objc func handleTap(_ sender: UITapGestureRecognizer) {
        delegate?.titleViewDidTapped()
    }
}

