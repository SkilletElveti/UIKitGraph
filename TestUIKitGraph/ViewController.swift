//
//  ViewController.swift
//  TestUIKitGraph
//
//  Created by Shubham Kamdi on 12/30/25.
//

import UIKit
import Combine
class ViewController: UIViewController {

        private let viewModel = ChartViewModel()
        private var cancellables = Set<AnyCancellable>()
       
        private var graph: GraphView?

        override func viewDidLoad() {
            super.viewDidLoad()
            setupGraph()
            setupBindings()
            
            // 2. Trigger the fetch
            Task {
                await viewModel.fetchData()
            }
        }

        private func setupGraph() {
            let graphView = GraphView(frame: CGRect(x: 20, y: 100, width: 350, height: 200))
            graphView.lineColor = .systemPurple
            view.addSubview(graphView)
            self.graph = graphView
        }

        private func setupBindings() {
            
            viewModel.$state
                .receive(on: RunLoop.main)
                .sink { [weak self] state in
                    self?.updateUI(with: state)
                }
                .store(in: &cancellables)
        }

        private func updateUI(with state: ChartViewModel.ChartState) {
   
            if state.isLoading {
            
                print("Loading...")
            }

            if let error = state.errorMessage {
                print("Error: \(error)")
                return
            }
            
            if !state.values.isEmpty {

                let cgPoints = state.values.map { CGFloat($0) }
                graph?.dataPoints = cgPoints
               
                
                print("Graph Updated with \(cgPoints.count) points")
            }
        }

}

