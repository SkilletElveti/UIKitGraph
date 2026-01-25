//
//  ViewController.swift
//  TestUIKitGraph
//
//  Created by Shubham Kamdi on 1/25/26.
//

import UIKit
import Combine
class ViewController: UIViewController {
    private let containerStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let chartContainerView = UIView()
    private let graphView = GraphView()
    private let backgroundStackView = UIStackView() // For the dividers
    private let labelsStackView = UIStackView() // For Max, Mid, Min labels
    
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let errorLabel = UILabel()
    private let emptyDataLabel = UILabel()
    private let refreshButton = UIButton(type: .system)
    
    var vm = ChartViewModel()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        // Trigger initial fetch
        Task { await vm.fetchData() }
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .systemBackground

        chartContainerView.translatesAutoresizingMaskIntoConstraints = false
        chartContainerView.heightAnchor.constraint(equalToConstant: 200).isActive = true

        setupBackgroundLines()

        graphView.translatesAutoresizingMaskIntoConstraints = false
        graphView.backgroundColor = .clear
        chartContainerView.addSubview(graphView)

        setupOverlayLabels()

        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        errorLabel.textColor = .red
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        
        emptyDataLabel.text = "No data available"
        emptyDataLabel.textAlignment = .center
        emptyDataLabel.isHidden = true
 
        refreshButton.setTitle("Refresh", for: .normal)
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)

        view.addSubview(containerStackView)
        containerStackView.addArrangedSubview(loadingIndicator)
        containerStackView.addArrangedSubview(errorLabel)
        containerStackView.addArrangedSubview(emptyDataLabel)
        containerStackView.addArrangedSubview(chartContainerView)
        containerStackView.addArrangedSubview(refreshButton)
        
        NSLayoutConstraint.activate([
            containerStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            containerStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            graphView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            graphView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            graphView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            graphView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor),
        ])
    }
    
    private func setupBackgroundLines() {
        backgroundStackView.axis = .vertical
        backgroundStackView.distribution = .equalSpacing // Spacers between dividers
        backgroundStackView.translatesAutoresizingMaskIntoConstraints = false
        
        for _ in 0..<3 {
            let divider = UIView()
            divider.backgroundColor = .tertiaryLabel // standard divider color
            divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
            backgroundStackView.addArrangedSubview(divider)
        }
        
        chartContainerView.addSubview(backgroundStackView)
        chartContainerView.sendSubviewToBack(backgroundStackView)
        
        NSLayoutConstraint.activate([
            backgroundStackView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            backgroundStackView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            backgroundStackView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            backgroundStackView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])
    }
    
    private func setupOverlayLabels() {
        labelsStackView.axis = .vertical
        labelsStackView.distribution = .equalSpacing
        labelsStackView.alignment = .leading
        labelsStackView.translatesAutoresizingMaskIntoConstraints = false

        for _ in 0..<3 {
            let label = UILabel()
            label.font = .systemFont(ofSize: 12)
            label.textColor = .secondaryLabel
            labelsStackView.addArrangedSubview(label)
        }
        
        chartContainerView.addSubview(labelsStackView)
        
        NSLayoutConstraint.activate([
            labelsStackView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            labelsStackView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            labelsStackView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            labelsStackView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])
    }
    
    // MARK: - Logic & Binding
    private func bindViewModel() {
        vm.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.updateView(with: state)
            }
            .store(in: &cancellables)
    }
    
    private func updateView(with state: ChartViewModel.ChartState) {
        loadingIndicator.stopAnimating()
        errorLabel.isHidden = true
        emptyDataLabel.isHidden = true
        chartContainerView.isHidden = true
        refreshButton.isHidden = true
        
        if state.isLoading {
            loadingIndicator.startAnimating()
        }
        else if let errorMessage = state.errorMessage {
            errorLabel.text = errorMessage
            errorLabel.isHidden = false
        }
        else if !state.values.isEmpty {
            chartContainerView.isHidden = false
            refreshButton.isHidden = false

            // Update Graph
            graphView.data = state.values
            
            // Update Labels
            updateLabels(data: state.values)
        }
        else {
            emptyDataLabel.isHidden = false
        }
    }
    
    private func updateLabels(data: [Double]) {
        guard let minY = data.min(), let maxY = data.max() else { return }
        let midY = (maxY + minY) / 2
        
        let labels = labelsStackView.arrangedSubviews.compactMap { $0 as? UILabel }
        if labels.count == 3 {
            labels[0].text = String(format: "%.2f", maxY) // Top
            labels[1].text = String(format: "%.2f", midY) // Middle
            labels[2].text = String(format: "%.2f", minY) // Bottom
        }
    }
    
    @objc private func refreshTapped() {
        Task { await vm.fetchData() }
    }
}
