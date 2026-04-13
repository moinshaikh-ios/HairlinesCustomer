//
//  UserGuideViewController.swift
//  B4 Driver
//
//  Created by Mac on 01/11/2018.
//  Copyright © 2018 MobInspire. All rights reserved.
//

import UIKit
import WebKit

class WebViewController: UIViewController {

    // MARK: - Variables & Constants
    
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var webView: WKWebView!
    @IBOutlet weak var textView: UITextView!
    
    var titleText = ""
    var link = "www.google.com"
    var htmlString = ""
    var isTermsPolicy = false
    var isFromSideMenu = false
    
    // MARK: - UIViewController Methods
    /*
    override func viewDidLoad() {
        super.viewDidLoad()
        webView.navigationDelegate = self
        
//        let font = UIFont(name: "ProximaNova-Regular", size: 16)
//        htmlString = "<span style=\"font-family: \(font!.fontName); font-size: \(font!.pointSize); color: #21367B\"> \(htmlString) </span>"
//
//        let tt = htmlString.htmlToAttributedString
//
//        if isTermsPolicy {
//            webView.isHidden = true
//            activityIndicator.isHidden = true
//            textView.attributedText = tt!
//
//        } else {
      //  textView.isHidden = true
           
       // }
    }
    *///
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if !isTermsPolicy {
            webView.navigationDelegate = self
        }
        
        
        //htmlString = "<!DOCTYPE html><html><body><p>" + htmlString + "</p></body></html>"
        
        let font = UIFont(name: "ProximaNova-Regular", size: 16)
        htmlString = "<span style=\"font-family: \(font!.fontName);justify-content:center; font-size: \(font!.pointSize); color: #323136\"> \(htmlString) </span>"
        
        let tt = htmlString.htmlToAttributedString
        
        if isTermsPolicy {
            webView.isHidden = true
            activityIndicator.isHidden = true
            textView.attributedText = tt

        } else {
            textView.isHidden = true
            activityIndicator.isHidden = false
            let myURL = URL(string:link)
            let myRequest = URLRequest(url: myURL!)
            webView.load(myRequest)
        }
    }
    
    /*
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.removeLargeNavigationBar()
        //setupLargeNavigationbar(title: titleText, detail: "", icon: nil)
        setUPNavigationbar(title: "Terms & Conditions".localized, detail: "", viewController: self)
        
        activityIndicator.isHidden = false
        activityIndicator.startAnimating()
        
        let myURL = URL(string:link)
        let myRequest = URLRequest(url: myURL!)
        webView.load(myRequest)
    }*///
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //self.removeLargeNavigationBar()
        //self.setUPNavigationbar(title: titleText, detail: "", viewController: self)
        textView.setContentOffset(CGPoint(x: 0.0, y: 0.0), animated: true)
        //setupLargeNavigationbar(title: titleText, detail: "".localized, icon: nil)
        self.setUPNavigationbar(title: titleText, detail: "", viewController: self)
        
        if isFromSideMenu {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                
                if User.shared.notificationBadge > 0 {
                    self.navigationItem.leftBarButtonItem?.addBadge(number: User.shared.notificationBadge,withOffset: CGPoint(x: 5, y: 20))
                } else {
                    self.navigationItem.leftBarButtonItem?.removeBadge()
                }
            }
        }
    }
}

extension WebViewController: WKUIDelegate, WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        activityIndicator.stopAnimating()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        activityIndicator.stopAnimating()
    }
}
