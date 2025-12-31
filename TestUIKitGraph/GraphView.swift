//
//  GraphView.swift
//  TestUIKitGraph
//
//  Created by Shubham Kamdi on 12/30/25.
//

import UIKit

class GraphView: UIView {
    
    // MARK: - Properties
    var dataPoints: [CGFloat] = [] {
        didSet { setNeedsLayout() }
    }
    
    var lineColor: UIColor = .systemBlue
    var lineWidth: CGFloat = 2.0
    var showGradient: Bool = true
    
    private let lineLayer = CAShapeLayer()
    private let gradientLayer = CAGradientLayer()
    private let fillMaskLayer = CAShapeLayer()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    private func setupLayers() {
        // Line Layer Setup
        lineLayer.fillColor = UIColor.clear.cgColor
        lineLayer.strokeColor = lineColor.cgColor
        lineLayer.lineWidth = lineWidth
        lineLayer.lineJoin = .round
        lineLayer.lineCap = .round
        layer.addSublayer(lineLayer)
        
        // Gradient Setup
        gradientLayer.colors = [
            lineColor.withAlphaComponent(0.5).cgColor,
            lineColor.withAlphaComponent(0.0).cgColor
        ]
        layer.addSublayer(gradientLayer)
        gradientLayer.mask = fillMaskLayer
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        drawGraph()
    }

    // MARK: - Drawing Logic
    private func drawGraph() {
        guard dataPoints.count > 1 else { return }

        let path = UIBezierPath()
        let fillPath = UIBezierPath()
        
        let width = bounds.width
        let height = bounds.height
        let maxData = dataPoints.max() ?? 1
        let minData = dataPoints.min() ?? 0
        let range = maxData - minData == 0 ? 1 : maxData - minData
        
        let stepX = width / CGFloat(dataPoints.count - 1)
        
        // Helper to calculate Y position
        func getY(for value: CGFloat) -> CGFloat {
            // Inverse Y because UIKit's 0,0 is top-left
            return height - ((value - minData) / range * height)
        }

        // Start Path
        let firstPoint = CGPoint(x: 0, y: getY(for: dataPoints[0]))
        path.move(to: firstPoint)
        fillPath.move(to: CGPoint(x: 0, y: height)) // Bottom-left for fill
        fillPath.addLine(to: firstPoint)

        for i in 1..<dataPoints.count {
            let point = CGPoint(x: CGFloat(i) * stepX, y: getY(for: dataPoints[i]))
            path.addLine(to: point)
            fillPath.addLine(to: point)
        }

        // Close fill path
        fillPath.addLine(to: CGPoint(x: width, y: height))
        fillPath.close()

        // Update Layers
        lineLayer.path = path.cgPath
        lineLayer.strokeColor = lineColor.cgColor
        
        if showGradient {
            gradientLayer.frame = bounds
            fillMaskLayer.path = fillPath.cgPath
            gradientLayer.isHidden = false
        } else {
            gradientLayer.isHidden = true
        }
    }
}
