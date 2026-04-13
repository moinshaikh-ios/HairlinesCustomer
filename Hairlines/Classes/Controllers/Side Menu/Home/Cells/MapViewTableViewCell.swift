//
//  MapViewTableViewCell.swift
//  test
//
//  Created by Mac on 9/23/18.
//  Copyright © 2018 Mac. All rights reserved.
//

import UIKit
import Foundation
import GoogleMaps
import ObjectMapper
import NVActivityIndicatorView

class MapViewTableViewCell: UITableViewCell, GMSMapViewDelegate {

    @IBOutlet weak var etaLabel: UIView!
    @IBOutlet weak var infoLabel: UILabel!
    @IBOutlet weak var mapView: GMSMapView!
    var route = Mapper<Route>().map(JSON: [:])!
    let sourceMarker = GMSMarker()
    let destinationMarker = GMSMarker()
    var markers = [GMSMarker]()
    var polyline: GMSPolyline?
    var currentMapZoom: Float = 0
    var mapTitle = ""
    var distances = [Double]()
    var durations = [Double]()
    var completionBlock : (() -> Void)?
    var spstatus = 0
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    class func instanceFromNib() -> MapViewTableViewCell {
        return UINib(nibName: "MapViewTableViewCell", bundle: nil).instantiate(withOwner: nil, options: nil)[0] as! MapViewTableViewCell
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

    class func cellForTableView(tableView: UITableView) -> MapViewTableViewCell {
        let kMapViewTableViewCellIdentifier = "kMapViewTableViewCellIdentifier"
        tableView.register(UINib(nibName: "MapViewTableViewCell", bundle: Bundle.main), forCellReuseIdentifier: kMapViewTableViewCellIdentifier)
        let cell = tableView.dequeueReusableCell(withIdentifier: kMapViewTableViewCellIdentifier) as! MapViewTableViewCell
        return cell
    }
    
    func showMapLoading() {
        let activityIndicator = NVActivityIndicatorView(frame: CGRect(x: Utility.getScreenWidth() - 30, y: 10, width: 30, height: 30))
        activityIndicator.type = .ballClipRotate
        activityIndicator.color = UIColor.buttonPrimary()
        activityIndicator.tag = 9003
        activityIndicator.startAnimating()
        self.contentView.addSubview(activityIndicator)
        self.contentView.bringSubviewToFront(activityIndicator)
        self.contentView.setNeedsLayout()
        self.contentView.setNeedsDisplay()
    }
    
    func hideMapLoading() {
        
        DispatchQueue.main.async {
            if let activityView = self.contentView.viewWithTag(9003) {
                activityView.removeFromSuperview()
            }
        }
    }
    
    func configureCell(sourceCoordinates: CLLocationCoordinate2D, destinationCoordinates: CLLocationCoordinate2D, map: GMSMapView) {
        showMapLoading()
        let origin = "\(sourceCoordinates.latitude),\(sourceCoordinates.longitude)"
        let destination = "\(destinationCoordinates.latitude),\(destinationCoordinates.longitude)"
        let urlString = "https://maps.googleapis.com/maps/api/directions/json?origin=\(origin)&destination=\(destination)&mode=driving&key=" +  kGoogleApiKey
        
        let url = URL(string: urlString)
        
        sourceMarker.icon = #imageLiteral(resourceName: "icon_pickup")
        sourceMarker.position = sourceCoordinates
        sourceMarker.map = mapView
        sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        
        destinationMarker.icon = #imageLiteral(resourceName: "icon_dropoff_location")
        destinationMarker.position = destinationCoordinates
        destinationMarker.map = mapView
        destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        
        
        URLSession.shared.dataTask(with: url!, completionHandler: {
            (data, response, error) in
            self.hideMapLoading()
            
            if error != nil {
                print("error: \(String(describing: error))")
                
            } else {
                
                do {
                    let json = try JSONSerialization.jsonObject(with: data!, options:.allowFragments) as! [String : AnyObject]
                    let routes = json["routes"] as! NSArray
                    //self.mapView.clear()
                    if let polyline = self.polyline {
                        polyline.map = nil
                    }
                    
                    OperationQueue.main.addOperation ({
                        
                        for route in routes {
                            let routeOverviewPolyline:NSDictionary = (route as! NSDictionary).value(forKey: "overview_polyline") as! NSDictionary
                            let points = routeOverviewPolyline.object(forKey: "points")
                            let path = GMSPath.init(fromEncodedPath: points! as! String)
                            self.polyline = GMSPolyline(path: path)
                            self.polyline?.strokeWidth = 3.0
                            self.polyline?.strokeColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
                            
                            let legs:NSArray = (route as! NSDictionary).value(forKey: "legs") as! NSArray
                            let leg:NSDictionary = legs.firstObject! as! NSDictionary
                            let duration = leg["duration"] as! NSDictionary
                            
                            let distance = leg["distance"] as! NSDictionary
                            var distanceValue: Float = 0.0
                            
                            if let distanceString = distance["value"] as? Float {
                                distanceValue = distanceString / 1000
                            }
                            
                            self.etaLabel.isHidden = false
                            
                            if self.spstatus == 3 {
                               self.infoLabel.text = "\(String(describing: (duration["text"])!)) * \(distanceValue.stringFormate(withCurrency: false)) Km"
                            }

                            
                            self.etaLabel.isHidden = false
                            //print("Source Corrd = \(sourceCoordinates)",  "Destination Corrd = \(destinationCoordinates)")
                            
                            let bounds = GMSCoordinateBounds(path: path!)
                            bounds.includingCoordinate(sourceCoordinates)
                            bounds.includingCoordinate(destinationCoordinates)
                            
                            self.mapView!.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 20.0))
                            // to fot complete polyline in screen
                            self.mapView.animate(with: GMSCameraUpdate.fit(GMSCoordinateBounds(path: (self.polyline?.path)!), withPadding: 20.0))
                            
                            self.polyline?.map = map
                        }
                    })
                    
                } catch let error as NSError {
                    print("error:\(error)")
                }
            }
        }).resume()
    }
    
    
//    func configureCellforPackageDetail(locations:[PackageLocation], status:Int) {
//        LocalizableMapView.setLanguage(viewController: self)
//
//        if status == 6 {
//
//            if let  pickup = locations.filter({$0.locationType == 1}).first {
//                let position = GMSCameraPosition(target: CLLocationCoordinate2D(latitude: pickup.latitude, longitude: pickup.longitude), zoom: 18, bearing: 0, viewingAngle: 0)
//                self.mapView.camera = position
//
//            } else {
//                let position = GMSCameraPosition(target: User.shared.locationManager.location?.coordinate ?? CLLocationCoordinate2D(), zoom: 18, bearing: 0, viewingAngle: 0)
//                self.mapView.camera = position
//            }
//
//        } else {
//
//            APIClient.shared.getdistanceFromGoogleMapForDetail(locations: locations) { (result, error) in
//
//                if error != nil {
//                    //error?.showErrorBelowNavigation(viewController: self)
//                    print(error?.localizedDescription ?? "")
//
//                } else {
//                    self.distances.removeAll()
//                    self.durations.removeAll()
//                    if let data = Mapper<Route>().map(JSONObject: result) {
//
//                        if data.routes.count > 0 {
//
//                            for route in data.routes {
//                                var distance = 0.0
//                                var duration = 0.0
//
//                                for leg in route.legs {
//                                    distance = distance + leg.value
//                                    duration = duration + leg.durationValue
//                                }
//
//                                self.distances.append(distance)
//                                self.durations.append(duration)
//                            }
//
//                            var maxdist = 0.0
//                            var maxTime = 0.0
//                            var pos = 0
//
//                            for index in 0..<self.distances.count {
//
//                                if maxdist < self.distances[index] {
//                                    maxdist = self.distances[index]
//                                    maxTime = self.durations[index]
//                                    pos = index
//                                }
//                            }
//
//                            self.mapTitle = "\(maxTime/60) mins * \(maxdist/1000) km"
//
//
//                            //self.infoLabel.text = self.mapTitle
//                            self.showPathForDetail(polyStr: data.routes[pos].polyline.points, mapView: self.mapView, locations: locations)
//
//                        } else {
//                            NSError.showErrorWithMessage(message: self.language[LocalizableMapView.routeError] ?? "", viewController: self.parentViewController!, type: .error)
//                            self.showPathForDetail(polyStr: "", mapView: self.mapView, locations: locations)
//                        }
//                    }
//                }
//            }
//        }
//    }
    
    func configureCellForSPTracking(package: JobDetail) {
                showMapLoading()
                destinationMarker.icon = #imageLiteral(resourceName: "icon_dropoff_location")
                destinationMarker.position = CLLocationCoordinate2D(latitude: package.destinationLat, longitude: package.destinationLong)
                destinationMarker.map = mapView
                destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)

                if sourceMarker.icon != #imageLiteral(resourceName: "icon_car") {
                    sourceMarker.icon = #imageLiteral(resourceName: "icon_car")
                    let oldCoord = sourceMarker.position
                    sourceMarker.position = CLLocationCoordinate2D(latitude: package.workerLat, longitude: package.workerLong)
                    sourceMarker.rotation = Utility.findBearingAngle(pointA: oldCoord, pointB: sourceMarker.position)
                    sourceMarker.map = mapView
                    sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)

                } else {
                    Utility.updateMarker(mapView: mapView, marker: sourceMarker, coordinates: CLLocationCoordinate2D(latitude: package.destinationLat, longitude: package.destinationLong), degree: Utility.findBearingAngle(pointA: sourceMarker.position, pointB: CLLocationCoordinate2D(latitude: package.destinationLat, longitude: package.destinationLong)))
                }

                drawPathOnMap(sourceCoordinates: CLLocationCoordinate2D(latitude: package.workerLat, longitude: package.workerLong), destinationCoordinates: CLLocationCoordinate2D(latitude: package.destinationLat, longitude: package.destinationLong), map: mapView)
        
    }
    
    
    
    func configureCellForCompletedPackage(packageDetail: JobDetail) {
        let spPath = GMSMutablePath()
        mapView.clear()

        for route in packageDetail.routeLocation {
            spPath.add(CLLocationCoordinate2D(latitude: route.latitude, longitude: route.longitude))
        }

        let destinationCoordinates = CLLocationCoordinate2D(latitude: packageDetail.destinationLat, longitude: packageDetail.destinationLat)
        let source = Mapper<RouteLocation>().map(JSONObject: [:])!
        source.latitude = packageDetail.workerLat
        source.longitude = packageDetail.workerLong

        let pickup = packageDetail.routeLocation.first ?? source
        let sourceCoordinates = CLLocationCoordinate2D(latitude: pickup.latitude, longitude: pickup.longitude)
        let bounds = GMSCoordinateBounds()
        mapView.camera = GMSCameraPosition(target: sourceCoordinates, zoom: currentMapZoom == 0 ? 14 : currentMapZoom, bearing: 0, viewingAngle: 0)

        sourceMarker.icon = #imageLiteral(resourceName: "icon_pickup")
        sourceMarker.position = sourceCoordinates
        sourceMarker.map = mapView
        sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        bounds.includingCoordinate(sourceCoordinates)

        for mark in markers {
            mark.map = nil
        }

        markers.removeAll()

        destinationMarker.icon = #imageLiteral(resourceName: "icon_dropoff_location")
        destinationMarker.position = destinationCoordinates
        destinationMarker.map = mapView
        destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        bounds.includingCoordinate(destinationCoordinates)


        let spPathpolyline = GMSPolyline(path:spPath)
        spPathpolyline.strokeWidth = 3.0
        spPathpolyline.geodesic = true
        spPathpolyline.strokeColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
        bounds.includingPath(spPath)
        bounds.includingCoordinate(sourceCoordinates)
        bounds.includingCoordinate(destinationCoordinates)

        spPathpolyline.map = self.mapView

        self.mapView.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 5.0))

        let update = GMSCameraUpdate.fit(bounds, withPadding: 5.0)
        self.mapView.moveCamera(update)
        self.mapView.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 15.0))

    }

    
    func drawPathOnMap(sourceCoordinates: CLLocationCoordinate2D, destinationCoordinates: CLLocationCoordinate2D, map: GMSMapView) {
        showMapLoading()
        
        sourceMarker.icon = #imageLiteral(resourceName: "icon_pickup")
        sourceMarker.position = sourceCoordinates
        sourceMarker.map = mapView
        sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        
        destinationMarker.icon = #imageLiteral(resourceName: "icon_dropoff_location")
        destinationMarker.position = destinationCoordinates
        destinationMarker.map = mapView
        destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        
        let origin = "\(sourceCoordinates.latitude),\(sourceCoordinates.longitude)"
        let destination = "\(destinationCoordinates.latitude),\(destinationCoordinates.longitude)"
        let urlString = "https://maps.googleapis.com/maps/api/directions/json?origin=\(origin)&destination=\(destination)&mode=driving&key=AIzaSyA9cdPYQDjczj_ug-m4tDsE_AHSZEfgLgA"
        let url = URL(string: urlString)

        
        URLSession.shared.dataTask(with: url!, completionHandler: {
            (data, response, error) in
             self.hideMapLoading()
                self.hideMapLoading()
            if error != nil {
                print("error: \(String(describing: error))")
                
            } else {
                
                do {
                    let json = try JSONSerialization.jsonObject(with: data!, options:.allowFragments) as! [String : AnyObject]
                    let routes = json["routes"] as! NSArray
                    //self.mapView.clear()
                    if let polyline = self.polyline {
                        polyline.map = nil
                    }
                    
                    OperationQueue.main.addOperation ({
                        
                        for route in routes {
                            let routeOverviewPolyline:NSDictionary = (route as! NSDictionary).value(forKey: "overview_polyline") as! NSDictionary
                            let points = routeOverviewPolyline.object(forKey: "points")
                            let path = GMSPath.init(fromEncodedPath: points! as! String)
                            self.polyline = GMSPolyline(path: path)
                            self.polyline?.strokeWidth = 3.0
                            self.polyline?.strokeColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
                            
                            let legs:NSArray = (route as! NSDictionary).value(forKey: "legs") as! NSArray
                            let leg:NSDictionary = legs.firstObject! as! NSDictionary
                            let duration = leg["duration"] as! NSDictionary
                            
                            let distance = leg["distance"] as! NSDictionary
                            var distanceValue: Float = 0.0
                            
                            if let distanceString = distance["value"] as? Float {
                                distanceValue = distanceString / 1000
                            }
                            
                            if self.spstatus == 3 {
                               self.infoLabel.text = "\(String(describing: (duration["text"])!)) * \(distanceValue.stringFormate(withCurrency: false)) Km"
                                
                            } else if self.spstatus == 0 {
                                self.infoLabel.text = "\(distanceValue.stringFormate(withCurrency: false)) Km Away."
                            }
                            
                            self.etaLabel.isHidden = false
//                            self.infoLabel.text = "Arriving In \(String(describing: (duration["text"])!))"
//                            self.infoLabel.isHidden = true
                            //print("Source Corrd = \(sourceCoordinates)",  "Destination Corrd = \(destinationCoordinates)")

                                let bounds = GMSCoordinateBounds(path: path!)
                                bounds.includingCoordinate(sourceCoordinates)
                                bounds.includingCoordinate(destinationCoordinates)
                                //self.mapView!.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 20.0))
                                // to fot complete polyline in screen
                            self.mapView.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 20.0))

                            self.polyline?.map = map
                        }
                    })
                    
                } catch let error as NSError {
                    print("error:\(error)")
                }
            }
        }).resume()
    }
    
    func showPath(polyStr :String, mapView: GMSMapView) {
        let destinationCoordinates = CLLocationCoordinate2D()
        let sourceCoordinates = CLLocationCoordinate2D()
        
        mapView.camera = GMSCameraPosition(target: sourceCoordinates, zoom: currentMapZoom == 0 ? 14 : currentMapZoom, bearing: 0, viewingAngle: 0)
        
        sourceMarker.icon = #imageLiteral(resourceName: "icon_pickup")
        sourceMarker.position = sourceCoordinates
        sourceMarker.map = mapView
        sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        
        for mark in markers {
            mark.map = nil
        }
        
        markers.removeAll()
        
//        if Package.shared.dropOffLocations.count > 1 {
//
//            for index in 0..<Package.shared.dropOffLocations.count - 1 {
//                let marker = GMSMarker()
//                marker.icon = Utility.drawText(text: points[index] as NSString, inImage: #imageLiteral(resourceName: "icon_dropoff_2"))
//                let coordinates = CLLocationCoordinate2D(latitude: Package.shared.dropOffLocations[index].lat, longitude: Package.shared.dropOffLocations[index].long)
//                marker.position = coordinates
//                marker.map = mapView
//                marker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
//
//                markers.append(marker)
//            }
//        }
        
        destinationMarker.icon = #imageLiteral(resourceName: "icon_dropoff_location")
        destinationMarker.position = destinationCoordinates
        destinationMarker.map = mapView
        destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
        let path = GMSPath(fromEncodedPath: polyStr)
        
        if let polyline = polyline {
            polyline.map = nil
        }
        polyline = GMSPolyline(path: path)
        polyline?.strokeWidth = 3.0
        polyline?.strokeColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
        polyline?.map = mapView // Your map view
        
            let bounds = GMSCoordinateBounds(path: path!)
            mapView.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 20.0))
            mapView.animate(with: GMSCameraUpdate.fit(GMSCoordinateBounds(path: self.polyline!.path!), withPadding: 20.0))
    }
    
    
//    func showPathForDetail(polyStr :String, mapView: GMSMapView, locations: [PackageLocation]) {
//        let destinationCoordinates = CLLocationCoordinate2D(latitude: (locations.last?.latitude)!, longitude: (locations.last?.longitude)!)
//        let sourceCoordinates = CLLocationCoordinate2D(latitude: locations[0].latitude, longitude: locations[0].longitude)
//
//        mapView.camera = GMSCameraPosition(target: sourceCoordinates, zoom: currentMapZoom == 0 ? 14 : currentMapZoom, bearing: 0, viewingAngle: 0)
//
//        sourceMarker.icon = #imageLiteral(resourceName: "icon_pickup")
//        sourceMarker.position = sourceCoordinates
//        sourceMarker.map = mapView
//        sourceMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
//
//        for mark in markers {
//            mark.map = nil
//        }
//
//        markers.removeAll()
//
//        if locations.count > 2 {
//
//            for index in 1..<locations.count - 1 {
//                let marker = GMSMarker()
//                marker.icon = Utility.drawText(text: points[index - 1] as NSString, inImage: #imageLiteral(resourceName: "icon_dropoff_2"))
//                let coordinates = CLLocationCoordinate2D(latitude: locations[index].latitude, longitude: locations[index].longitude)
//                marker.position = coordinates
//                marker.map = mapView
//                marker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
//
//                markers.append(marker)
//            }
//        }
//
//        destinationMarker.icon = Utility.drawText(text: points[locations.count - 2] as NSString, inImage: #imageLiteral(resourceName: "icon_dropoff_2"))
//        destinationMarker.position = destinationCoordinates
//        destinationMarker.map = mapView
//        destinationMarker.groundAnchor = CGPoint(x: 0.5, y: 0.5)
//        let path = GMSPath(fromEncodedPath: polyStr)
//
//        if let polyline = polyline {
//            polyline.map = nil
//        }
//        polyline = GMSPolyline(path: path)
//        polyline?.strokeWidth = 3.0
//        polyline?.strokeColor = #colorLiteral(red: 0.2549019754, green: 0.2745098174, blue: 0.3019607961, alpha: 1)
//        polyline?.map = mapView // Your map view
//
//            let bounds = GMSCoordinateBounds(path: path!)
//            mapView.animate(with: GMSCameraUpdate.fit(bounds, withPadding: 20.0))
//            mapView.animate(with: GMSCameraUpdate.fit(GMSCoordinateBounds(path: self.polyline!.path!), withPadding: 20.0))
//    }
}
