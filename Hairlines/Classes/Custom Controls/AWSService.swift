//
//  AWSService.swift
//  Gossyp
//
//  Created by Junaid ios on 20/05/2020.
//  Copyright © 2020 Junaid ios. All rights reserved.
//

import Foundation
import AWSS3

//bucket name
//let S3BucketName = "rideshare2vote" // staging
let S3BucketName = "hairlines-lives"   // live

class AWSService {
    var preSignedURLString = ""

//    func getPreSignedURL( S3DownloadKeyName: String)->String{
//        let getPreSignedURLRequest = AWSS3GetPreSignedURLRequest()
//        getPreSignedURLRequest.httpMethod = AWSHTTPMethod.GET
//        getPreSignedURLRequest.key = S3DownloadKeyName
//        getPreSignedURLRequest.bucket = S3BucketName
//        getPreSignedURLRequest.expires = Date(timeIntervalSinceNow: 7200)
//        
//        AWSS3PreSignedURLBuilder.default().getPreSignedURL(getPreSignedURLRequest).continueWith { (task:AWSTask<NSURL>) -> Any? in
//            if let error = task.error as NSError? {
//                print("Error: \(error)")
//                return nil
//            }
//            self.preSignedURLString = (task.result?.absoluteString)!
//            return nil
//        }
//        return self.preSignedURLString
//    }
    
    func getPreSignedURL(S3DownloadKeyName: String) -> String {
        // Since the API provides a public URL, use it directly
        self.preSignedURLString = S3DownloadKeyName
        return self.preSignedURLString
    }
    
}

