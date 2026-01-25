//
//  GraphView.swift
//  TestUIKitGraph
//
//  Created by Shubham Kamdi on 12/30/25.
//

import UIKit

import UIKit
import os.log

class GraphView: UIView {
    
    // MARK: - Properties
    private let shapeLayer = CAShapeLayer()
    
    // Create a custom log category for drawing performance
    private let logger = OSLog(subsystem: Bundle.main.bundleIdentifier ?? "com.app", category: "DrawingPerformance")
    
    var data: [Double] = [] {
        didSet {
            // Needs layout triggers layoutSubviews, which calls drawChart
            setNeedsLayout()
        }
    }
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayer()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayer()
    }
    
    private func setupLayer() {
        shapeLayer.lineWidth = 2
        shapeLayer.lineCap = .round
        shapeLayer.lineJoin = .round
        shapeLayer.fillColor = UIColor.clear.cgColor
        layer.addSublayer(shapeLayer)
    }
    
    // MARK: - Drawing Logic
    override func layoutSubviews() {
        super.layoutSubviews()
        drawChart()
    }
    
    private func drawChart() {
        let startTime = CFAbsoluteTimeGetCurrent()
        guard !data.isEmpty else {
            shapeLayer.path = nil
            return
        }
        let minY = data.min() ?? 0
        let maxY = data.max() ?? 0
        let yAxis = maxY - minY
        let denom = yAxis == 0 ? 1 : yAxis
        let priceChange = (data.last ?? 0) - (data.first ?? 0)
        let lineColor = priceChange >= 0 ? UIColor.green : UIColor.red
        let path = UIBezierPath()
        let width = bounds.width
        let height = bounds.height
        let count = CGFloat(data.count)
        for (index, value) in data.enumerated() {
            let xPosition = width / count * CGFloat(index + 1)
            let normalizedY = CGFloat((value - minY) / denom)
            let yPosition = (1 - normalizedY) * height
            
            if index == 0 {
                path.move(to: CGPoint(x: xPosition, y: yPosition))
            } else {
                path.addLine(to: CGPoint(x: xPosition, y: yPosition))
            }
        }
        shapeLayer.path = path.cgPath
        shapeLayer.strokeColor = lineColor.cgColor
        shapeLayer.shadowColor = lineColor.cgColor
        shapeLayer.shadowOffset = CGSize(width: 0, height: 10)
        shapeLayer.shadowRadius = 10
        shapeLayer.shadowOpacity = 1.0
        let timeElapsed = (CFAbsoluteTimeGetCurrent() - startTime) * 1000
        os_log("🎨 GRAPH DRAW: Plotted %d points in %.4f msec", log: logger, type: .debug, data.count, timeElapsed)
    }
}
