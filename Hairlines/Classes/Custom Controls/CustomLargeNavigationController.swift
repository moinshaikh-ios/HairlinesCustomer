//
//  CustomLargeNavigationController.swift
//  MobiMover
//
//  Created by Zeshan on 28/01/2019.
//  Copyright © 2019 UmerFarooq. All rights reserved.
//

import UIKit

class CustomLargeNavigationController: UINavigationController, UINavigationControllerDelegate {

    var titleView: CategoryTitleView = CategoryTitleView.instanceFromNib()
    private var customNavigationView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        setUpNavigationBar()
        self.delegate = self
    }
    
    func setUpNavigationBar(title:String?, detail: String?, icon: UIImage?, imageUrl: String? = nil, rightSpace: CGFloat = 0,leftSpace: CGFloat = 70) {
        
        self.navigationBar.backgroundColor = #colorLiteral(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        self.navigationBar.prefersLargeTitles = !hideLargeTitleForTheWholeApp
        self.navigationItem.largeTitleDisplayMode = .always
        customNavigationView = UIView.init(frame: CGRect(x: leftSpace, y: 0, width: Utility.getScreenWidth() - (70 + rightSpace), height: self.navigationBar.bounds.height))
        customNavigationView.addSubview(titleView)
        customNavigationView.clipsToBounds = true
        customNavigationView.isUserInteractionEnabled = false
        self.navigationBar.addSubview(customNavigationView)
        titleView.titleLabel.isHidden = true
        titleView.detailLabel.isHidden = true
        titleView.iconView.isHidden = true
        
        if let icon = icon {
            titleView.iconView.isHidden = false
            titleView.iconView.image = icon
        }
        
        if let imageUrl = URL(string: imageUrl ?? "") {
            titleView.iconView.isHidden = false
            titleView.iconView.af_setImage(withURL: imageUrl, placeholderImage: icon)
        }
        
        if let title = title {
            titleView.titleLabel.isHidden = false
            titleView.titleLabel.text = title
        }
        
        if let detail = detail, !hideLargeTitleForTheWholeApp {
            titleView.detailLabel.isHidden = false
            titleView.detailLabel.text = detail
        }
        
        self.navigationBar.layer.masksToBounds = false
        self.navigationBar.layer.shadowColor = UIColor.black.cgColor
        self.navigationBar.layer.shadowOpacity = 0.16
        self.navigationBar.layer.shadowOffset = CGSize(width: 0.0, height: 2.0)
        self.navigationBar.layer.shadowRadius = 3
    }

    func deleteLargeNavigationBar() {
        self.navigationBar.prefersLargeTitles = false
        self.navigationItem.largeTitleDisplayMode = .never
        customNavigationView.removeFromSuperview()
    }
}
