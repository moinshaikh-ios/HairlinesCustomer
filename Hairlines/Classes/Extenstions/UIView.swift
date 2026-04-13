//
//  UIView+VT.swift
//  Labour Choice
//
//  Created by Umair on 03/07/2017.
//  Copyright © 2017 Umair Afzal. All rights reserved.
//

import Foundation
import UIKit
import AudioToolbox

enum VerticalLocation: String {
    case bottom
    case top
}

enum UIViewCorners: String {
    case bottomLeft
    case topLeft
    case topRight
    case bottomRight
}

@IBDesignable
class DesignableView: UIView {
}

@IBDesignable
class DesignableButton: UIButton {
}

@IBDesignable
class DesignableLabel: UILabel {
}

typealias GradientPoints = (startPoint: CGPoint, endPoint: CGPoint)
let gradient: CAGradientLayer = CAGradientLayer()

enum GradientOrientation {
    case topRightBottomLeft
    case topLeftBottomRight
    case horizontal
    case vertical
    case right
    case left
    
    var startPoint: CGPoint {
        return points.startPoint
    }
    
    var endPoint: CGPoint {
        return points.endPoint
    }
    
    var points: GradientPoints {
        switch self {
        case .topRightBottomLeft:
            return (CGPoint.init(x: 0.0, y: 1.0), CGPoint.init(x: 1.0, y: 0.0))
        case .topLeftBottomRight:
            return (CGPoint.init(x: 0.0, y: 0.0), CGPoint.init(x: 1, y: 1))
        case .horizontal:
            return (CGPoint.init(x: 0.0, y: 0.5), CGPoint.init(x: 1.0, y: 0.5))
        case .vertical:
            return (CGPoint.init(x: 0.0, y: 0.0), CGPoint.init(x: 0.0, y: 1.0))
        case .right:
            return (CGPoint.init(x: 0.5, y: 0.5), CGPoint.init(x: 1.0, y: 0.5))
        case .left:
            return (CGPoint.init(x: 0.0, y: 0.5), CGPoint.init(x: 0.5, y: 0.5))
        }
    }
}

enum RoundEdges {
    case topLeft
    case topRight
    case bottomLeft
    case BottomRight
    case allEdges
}

enum ShadowDirections {
    case topToLeft
    case topToRight
    case leftTobottom
    case rightToBottom
    case all
}


extension UIView {

    var visibleRect: CGRect? {
        guard let superview = superview else { return nil }
        return frame.intersection(superview.bounds)
    }
    
    @IBInspectable
    var isCirculer: Bool {

        get {
            return layer.cornerRadius == min(self.frame.width, self.frame.height) / CGFloat(2.0) ? true : false
        }

        set {

            if newValue {
                layer.cornerRadius = self.frame.height/2
                self.clipsToBounds = true

            } else {
                layer.cornerRadius = 0.0
                self.clipsToBounds = false
            }
        }
    }

    @IBInspectable
    var cornerRadius: CGFloat {

        get {
            return layer.cornerRadius
        }

        set {
            layer.cornerRadius = newValue
        }
    }

    @IBInspectable
    var borderWidth: CGFloat {
        
        get {
            return layer.borderWidth
        }

        set {
            layer.borderWidth = newValue
        }
    }

    @IBInspectable
    var borderColor: UIColor? {

        get {

            if let color = layer.borderColor {
                return UIColor(cgColor: color)
            }
            return nil
        }

        set {

            if let color = newValue {
                layer.borderColor = color.cgColor

            } else {
                layer.borderColor = nil
            }
        }
    }

    @IBInspectable
    var shadowRadius: CGFloat {

        get {
            return layer.shadowRadius
        }

        set {
            layer.shadowRadius = newValue
        }
    }

    @IBInspectable
    var shadowOpacity: Float {

        get {
            return layer.shadowOpacity
        }

        set {
            layer.shadowOpacity = newValue
        }
    }

    @IBInspectable
    var shadowOffset: CGSize {

        get {
            return layer.shadowOffset
        }

        set {
            layer.shadowOffset = newValue
        }
    }

    @IBInspectable
    var shadowColor: UIColor? {

        get {

            if let color = layer.shadowColor {
                return UIColor(cgColor: color)
            }
            return nil
        }

        set {

            if let color = newValue {
                layer.shadowColor = color.cgColor

            } else {
                layer.shadowColor = nil
            }
        }
    }

    func addTopBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: 0, width: self.frame.size.width, height: width)
        self.layer.addSublayer(border)
    }

    func addRightBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: self.frame.size.width - width, y: 0, width: width, height: self.frame.size.height)
        self.layer.addSublayer(border)
    }

    func addBottomBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: self.frame.size.height - width, width: self.frame.size.width, height: width)
        self.layer.addSublayer(border)
    }

    func addLeftBorderWithColor(color: UIColor, width: CGFloat) {
        let border = CALayer()
        border.backgroundColor = color.cgColor
        border.frame = CGRect(x: 0, y: 0, width: width, height: self.frame.size.height)
        self.layer.addSublayer(border)
    }

    func addShadow(location: VerticalLocation, color: UIColor = .black, opacity: Float = 0.5, radius: CGFloat = 5.0) {

        switch location {

        case .bottom:
            addShadow(offset: CGSize(width: 0, height: 10), color: color, opacity: opacity, radius: radius)

        case .top:
            addShadow(offset: CGSize(width: 0, height: -1.5), color: color, opacity: opacity, radius: radius)
        }
    }

    func addShadow(offset: CGSize, color: UIColor = .black, opacity: Float = 0.5, radius: CGFloat = 5.0) {
        self.layer.masksToBounds = false
        self.layer.shadowColor = color.cgColor
        self.layer.shadowOffset = offset
        self.layer.shadowOpacity = opacity
        self.layer.shadowRadius = radius
    }

    func snapshot() -> UIImage {
        UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result!
    }

    func roundCorner(uiViewCorner: UIViewCorners, radius: CGFloat = 5.0) {

        switch uiViewCorner {

        case .topLeft:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.topLeft], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer

        case .topRight:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.topRight], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer

        case .bottomLeft:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.bottomLeft], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer

        case .bottomRight:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.bottomRight], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer
        }
    }

    func roundCorners(uiViewCorners: VerticalLocation, radius: CGFloat = 5.0) {

        switch uiViewCorners {

        case .top:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer
            self.layoutIfNeeded()

        case .bottom:
            let maskPath = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners:[.bottomLeft, .bottomRight], cornerRadii: CGSize.init(width: radius, height: radius))
            let maskLayer = CAShapeLayer()
            maskLayer.frame = self.bounds
            maskLayer.path = maskPath.cgPath
            self.layer.mask = maskLayer
            self.layoutIfNeeded()
        }
    }
    
    func addRoundCorners(cornerRadius: CGFloat, borderColor: UIColor, borderWidth: CGFloat) {
        self.layer.masksToBounds = false
        self.layer.cornerRadius = cornerRadius
        self.layer.borderWidth = borderWidth
        self.layer.borderColor = borderColor.cgColor
    }
    
    
    func addDropShadowToRoundedCorners(cornerShadowPath: UIRectCorner, edges : [RoundEdges], radius: CGFloat = 30, shadowDirection : ShadowDirections = .topToLeft, offset : Int = 2, shadowOpacity : Float = 1.0, shadowRadius : CGFloat = 2.0) {
        
        // Get rounded corners
        var maskedCorners: CACornerMask = CACornerMask()
        
        for corner in edges {
            
            switch corner {
                
            case .topLeft:
                maskedCorners.insert(.layerMinXMinYCorner)
                break
                
            case .topRight:
                maskedCorners.insert(.layerMaxXMinYCorner)
                break
                
            case .bottomLeft:
                maskedCorners.insert(.layerMinXMaxYCorner)
                break
                
            case .BottomRight:
                maskedCorners.insert(.layerMaxXMaxYCorner)
                break
                
            case .allEdges:
                maskedCorners.insert(.layerMinXMinYCorner)
                maskedCorners.insert(.layerMaxXMinYCorner)
                maskedCorners.insert(.layerMinXMaxYCorner)
                maskedCorners.insert(.layerMaxXMaxYCorner)
                break
            }
        }
        
        
        //get shadowDirections
        var shadowOffset : CGSize?
        
        switch shadowDirection {
            
        case .topToLeft:
            shadowOffset = CGSize(width: -offset, height: -offset)
            break
            
        case .topToRight:
            shadowOffset = CGSize(width: offset, height: -offset)
            break
            
        case .leftTobottom:
            shadowOffset = CGSize(width: -offset, height: offset)
            break
            
        case .rightToBottom:
            shadowOffset = CGSize(width: offset, height: offset)
            break
            
        case .all:
            shadowOffset = CGSize(width: 0, height: 0)
            break
        }
        
        let shadowLayer = CAShapeLayer()
        shadowLayer.path = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: cornerShadowPath, cornerRadii: CGSize(width: radius, height: radius)).cgPath
        
        // For sharp edges, try to keep shadow rdaius less than offset
        self.layer.shadowColor = UIColor.red.cgColor
        self.layer.shadowPath = shadowLayer.path
        self.layer.shadowOffset = shadowOffset!
        self.layer.shadowOpacity = shadowOpacity
        self.layer.shadowRadius = shadowRadius
        self.layer.cornerRadius = radius
        self.layer.maskedCorners = maskedCorners
    }

    func fadeIn(duration: TimeInterval = 0.5, delay: TimeInterval = 0.0, completion: @escaping ((Bool) -> Void) = {(finished: Bool) -> Void in }) {
        self.alpha = 0.0

        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.isHidden = false
            self.alpha = 1.0
        }, completion: completion)
    }

    func fadeOut(duration: TimeInterval = 0.5, delay: TimeInterval = 0.0, completion: @escaping (Bool) -> Void = {(finished: Bool) -> Void in }) {
        self.alpha = 1.0

        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 0.0
        }) { (completed) in
            self.isHidden = true
            completion(true)
        }
    }
    
    var parentViewController: UIViewController? {
        var parentResponder: UIResponder? = self
        
        while parentResponder != nil {
            parentResponder = parentResponder!.next
            
            if let viewController = parentResponder as? UIViewController {
                return viewController
            }
        }
        
        return nil
    }
    
    
    func pulsate() {
        let pulse = CASpringAnimation(keyPath: "transform.scale")
        pulse.duration = 0.6
        pulse.fromValue = 0.95
        pulse.toValue = 1.0
        pulse.autoreverses = true
        pulse.repeatCount = 2
        pulse.initialVelocity = 0.5
        pulse.damping = 1.0
        layer.add(pulse, forKey: "pulse")
    }
    
    func flash() {
        let flash = CABasicAnimation(keyPath: "opacity")
        flash.duration = 0.5
        flash.fromValue = 1
        flash.toValue = 0.1
        flash.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        flash.autoreverses = true
        flash.repeatCount = 3
        layer.add(flash, forKey: nil)
    }
    
    func shake() {
        let shake = CABasicAnimation(keyPath: "position")
        shake.duration = 0.1
        shake.repeatCount = 2
        shake.autoreverses = true
        let fromPoint = CGPoint(x: center.x - 5, y: center.y)
        let fromValue = NSValue(cgPoint: fromPoint)
        let toPoint = CGPoint(x: center.x + 5, y: center.y)
        let toValue = NSValue(cgPoint: toPoint)
        shake.fromValue = fromValue
        shake.toValue = toValue
        layer.add(shake, forKey: "position")
        AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
    }
    
    func applyGradient(colours: [UIColor]) -> Void {
        self.applyGradient(colours: colours, locations: nil)
    }
    
    func applyGradient(colours: [UIColor], locations: [NSNumber]?) -> Void {
        gradient.frame = self.bounds
        gradient.colors = colours.map { $0.cgColor }
        gradient.locations = locations
        self.layer.insertSublayer(gradient, at: 0)
    }
    
    func applyGradient(withColours colours: [UIColor], gradientOrientation orientation: GradientOrientation) {
        self.layoutIfNeeded()
        if let layer = layer.sublayers?[0] as? CAGradientLayer {
            layer.removeFromSuperlayer()
        }
        gradient.frame = self.bounds
        gradient.colors = colours.map { $0.cgColor }
        gradient.startPoint = orientation.startPoint
        gradient.endPoint = orientation.endPoint
        self.layer.insertSublayer(gradient, at: 0)
    }
    
    func addGradient(_ startPoint: CGPoint, endPoint: CGPoint, startColor:CGColor, endColor: CGColor) {
        layer.sublayers?[0].removeFromSuperlayer()
        let gradient: CAGradientLayer = CAGradientLayer()
        gradient.frame = bounds
        gradient.startPoint = startPoint // CGPoint(x: 0.0, y: 0.5)
        gradient.endPoint = endPoint // CGPoint(x: 1.0, y: 0.5)
        gradient.colors = [startColor , endColor]
        layer.insertSublayer(gradient, at: 0)
        
    }
    
    
    func applyGradient(withColours colours: [UIColor], gradientOrientation orientation: GradientOrientation, radius: CGFloat) {
        self.layoutIfNeeded()
        gradient.frame = self.bounds
        gradient.colors = colours.map { $0.cgColor }
        gradient.startPoint = orientation.startPoint
        gradient.endPoint = orientation.endPoint
        
        if radius != 0.0 {
            self.layer.cornerRadius = radius
            self.layer.masksToBounds = true
        }
        
        
        self.layer.insertSublayer(gradient, at: 0)
    }
    
}

extension UIStackView {
    
    func addBackground(color: UIColor) {
        let subview = UIView(frame: bounds)
        subview.backgroundColor = color
        subview.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(subview, at: 0)
    }
    
}


// Gesture
extension UIView {
    
    func addTapGesture(target: Any?, action: Selector?) {
        let tap = UITapGestureRecognizer(target: target, action:action)
        // To fix a bug when there is a tableView or Collection View the tap gesture prevents did select cell
        tap.cancelsTouchesInView = false
        
        self.addGestureRecognizer(tap)
        self.isUserInteractionEnabled = true
    }
    
}


@IBDesignable
class VTUIView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.layoutIfNeeded()
        self.setNeedsDisplay()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.layoutIfNeeded()
        self.setNeedsDisplay()
    }
    
    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
        self.layoutIfNeeded()
        self.setNeedsDisplay()
    }
    
    @IBInspectable
    var isCircular: Bool {
        // 0 , true , false
        get {
            return layer.cornerRadius == min(self.frame.width, self.frame.height) / CGFloat(2.0) ? true : false
        }
        
        set {
            
            if newValue {
                layer.cornerRadius = self.frame.height/2
                self.clipsToBounds = true
                
            } else {
                layer.cornerRadius = 0.0
                self.clipsToBounds = false
            }
        }
    }
    /*
    @IBInspectable
    var cornerRadius: CGFloat {
        
        get {
            return layer.cornerRadius
        }
        
        set {
            layer.cornerRadius = newValue
        }
    }
    
    @IBInspectable
    var borderWidth: CGFloat {
        
        get {
            return layer.borderWidth
        }
        
        set {
            layer.borderWidth = newValue
        }
    }
    
    @IBInspectable
    var borderColor: UIColor? {
        
        get {
            
            if let color = layer.borderColor {
                return UIColor(cgColor: color)
            }
            return nil
        }
        
        set {
            
            if let color = newValue {
                
                DispatchQueue.main.async {
                    self.layer.borderColor = color.cgColor
                }
                
            } else {
                layer.borderColor = nil
            }
        }
    }
    
    @IBInspectable
    var shadowRadius: CGFloat {
        
        get {
            return layer.shadowRadius
        }
        
        set {
            layer.shadowRadius = newValue
        }
    }
    
    @IBInspectable
    var shadowOpacity: Float {
        
        get {
            return layer.shadowOpacity
        }
        
        set {
            layer.shadowOpacity = newValue
        }
    }
    
    @IBInspectable
    var shadowOffset: CGSize {
        
        get {
            return layer.shadowOffset
        }
        
        set {
            layer.shadowOffset = newValue
        }
    }
    
    @IBInspectable
    var shadowColor: UIColor? {
        
        get {
            
            if let color = layer.shadowColor {
                return UIColor(cgColor: color)
            }
            return nil
        }
        
        set {
            
            if let color = newValue {
                layer.shadowColor = color.cgColor
                
            } else {
                layer.shadowColor = nil
            }
        }
    }
    */
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        
    }
    
}



@IBDesignable
public class Gradient: UIView {
    @IBInspectable var startColor:   UIColor = .black { didSet { updateColors() }}
    @IBInspectable var endColor:     UIColor = .white { didSet { updateColors() }}
    @IBInspectable var startLocation: Double =   0.05 { didSet { updateLocations() }}
    @IBInspectable var endLocation:   Double =   0.95 { didSet { updateLocations() }}
    @IBInspectable var horizontalMode:  Bool =  false { didSet { updatePoints() }}
    @IBInspectable var diagonalMode:    Bool =  false { didSet { updatePoints() }}

    override public class var layerClass: AnyClass { CAGradientLayer.self }

    var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }

    func updatePoints() {
        if horizontalMode {
            gradientLayer.startPoint = diagonalMode ? .init(x: 1, y: 0) : .init(x: 0, y: 0.5)
            gradientLayer.endPoint   = diagonalMode ? .init(x: 0, y: 1) : .init(x: 1, y: 0.5)
        } else {
            gradientLayer.startPoint = diagonalMode ? .init(x: 0, y: 0) : .init(x: 0.5, y: 0)
            gradientLayer.endPoint   = diagonalMode ? .init(x: 1, y: 1) : .init(x: 0.5, y: 1)
        }
    }
    func updateLocations() {
        gradientLayer.locations = [startLocation as NSNumber, endLocation as NSNumber]
    }
    func updateColors() {
        gradientLayer.colors = [startColor.cgColor, endColor.cgColor]
    }
    override public func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updatePoints()
        updateLocations()
        updateColors()
    }

}
