////
////  Tiers.swift
////  Hairlines
////
////  Created by Moin on 05/01/2026.
////  Copyright © 2026 HareCut. All rights reserved.
////
//
////
////  Services.swift
////  TradesMen
////
////  Created by Umer mac on 28/02/2019.
////  Copyright © 2019 UmerFarooq. All rights reserved.
////
//
//import Foundation
//import ObjectMapper
//
//typealias TiersCompletionHandler = (_ result: Tiers, _ error: NSError?) -> Void
//
//class Tiers: Mappable {
//
//    var id: String = ""
//    var name: String = ""
//
//    required init?(map: Map) {}
//
//    func mapping(map: Map) {
//        id   <- map["_id"]
//        name <- map["name"]
//    }
//
//    
//    func getTiers(type:String,viewController: UIViewController, completionBlock: @escaping TiersCompletionHandler) {
//        Utility.showLoading(viewController: viewController)
//        
//        APIClient.shared.getTiers(type: type) { (result, error) in
//            Utility.hideLoading(viewController: viewController)
//            
//            if error != nil {
//                error?.showErrorBelowNavigation(viewController: viewController)
//                completionBlock(self, error)
//                
//            } else {
//                
//                if let data = Mapper<Tiers>().map(JSONObject: result) {
//                    completionBlock(data, nil)
//                }
//            }
//        }
//    }
//}

struct Tier: Decodable {
    let id: String
    let name: String
    let description: String
    let status: Int
    let isArchive: Bool
    let chargePerSquareFoot: Double
    let estimatedTimeInMinutes: Int
    let type: Int
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name
        case description
        case status
        case isArchive
        case chargePerSquareFoot
        case estimatedTimeInMinutes
        case type
        case updatedAt
    }
}


struct TiersResponse: Decodable {
    let success: Int
    let message: String
    let data: [Tier]
    let response: Int
}

