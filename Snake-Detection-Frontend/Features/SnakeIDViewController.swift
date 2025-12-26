//
//  SnakeIDViewController.swift
//  learn
//
//  Created by De Silva Anuradha on 2025-12-25.
//


import UIKit
import PhotosUI

class SnakeIDViewController: UIViewController {

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .systemGray6
        iv.layer.cornerRadius = 12
        iv.clipsToBounds = true
        iv.image = UIImage(systemName: "photo.badge.plus")
        iv.tintColor = .systemGray3
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let resultLabel: UILabel = {
        let label = UILabel()
        label.text = "Identify Snake"
        label.font = UIFont.systemFont(ofSize: 28, weight: .heavy)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let selectButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Select Photo"
        config.baseBackgroundColor = .systemBlue
        config.cornerStyle = .capsule
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(imageView)
        view.addSubview(resultLabel)
        view.addSubview(selectButton)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.4),
            
            resultLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 30),
            resultLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            resultLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            selectButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            selectButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            selectButton.widthAnchor.constraint(equalToConstant: 200),
            selectButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupActions() {
        selectButton.addTarget(self, action: #selector(didTapButton), for: .touchUpInside)
    }
    
    @objc private func didTapButton() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func runPrediction(on image: UIImage) {
        resultLabel.text = "Analyzing..."
        
        // Call our isolated Service
        SnakeMLService.shared.classify(image: image) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self, let result = result else {
                    self?.resultLabel.text = "Could not identify"
                    return
                }
                
                self.resultLabel.text = "\(result.name)\n\(result.confidence)%"
                self.resultLabel.textColor = result.isDangerous ? .systemRed : .label
            }
        }
    }
}

// MARK: - Picker Delegate
extension SnakeIDViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        guard let item = results.first?.itemProvider,
              item.canLoadObject(ofClass: UIImage.self) else { return }
        
        item.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            if let uiImage = image as? UIImage {
                DispatchQueue.main.async {
                    self?.imageView.image = uiImage
                    self?.runPrediction(on: uiImage)
                }
            }
        }
    }
}
