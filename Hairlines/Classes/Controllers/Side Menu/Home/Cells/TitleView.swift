//
//  titleView.swift
//  PamperMoiBusiness
//
//  Created by Umar@MobInspire on 16/02/2018.
//  Copyright © 2018 Umar@MobInspire. All rights reserved.
//

import UIKit

protocol TitleViewDelegate {
    func titleViewDidTapped()
}

class TitleView: UIView {

    // Mark : - Variables & Constants

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabelText: UILabel!
    @IBOutlet weak var arrowDownImageView: UIImageView!

    var title = ""
    var delegate:TitleViewDelegate?

    class func instanceFromNib() -> TitleView {
        return UINib(nibName: "TitleView", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! TitleView
    }

    func setupTitleView() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        containerView.addGestureRecognizer(tap)
        titleLabelText.text = self.title.localized
    }

    // function which is triggered when handleTap is called
    @objc func handleTap(_ sender: UITapGestureRecognizer) {
        delegate?.titleViewDidTapped()
    }
}
