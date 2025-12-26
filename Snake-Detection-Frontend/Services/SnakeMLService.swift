//
//  SnakeMLService.swift
//  learn
//
//  Created by De Silva Anuradha on 2025-12-25.
//

import UIKit
import CoreML
import Vision

// Define a simple struct to pass data back easily
struct PredictionResult {
    let name: String
    let confidence: Int
    let isDangerous: Bool
}

class SnakeMLService {
    
    // Singleton pattern (optional, but good for services)
    static let shared = SnakeMLService()
    
    private var model: VNCoreMLModel?
    
    init() {
        configureModel()
    }
    
    private func configureModel() {
        do {
            let config = MLModelConfiguration()
            // Ensure this class name matches your MLPackage file exactly
            let snakeModel = try SnakeClassifier(configuration: config).model
            self.model = try VNCoreMLModel(for: snakeModel)
        } catch {
            print("❌ Error loading model: \(error)")
        }
    }
    
    func classify(image: UIImage, completion: @escaping (PredictionResult?) -> Void) {
        guard let model = self.model, let ciImage = CIImage(image: image) else {
            completion(nil)
            return
        }
        
        let request = VNCoreMLRequest(model: model) { request, error in
            guard let results = request.results as? [VNClassificationObservation],
                  let topResult = results.first else {
                completion(nil)
                return
            }
            
            // Clean up string
            let cleanName = topResult.identifier.replacingOccurrences(of: "_", with: " ").capitalized
            let confidenceScore = Int(topResult.confidence * 100)
            let dangerous = ["Viper", "Cobra", "Krait"].contains { cleanName.contains($0) }
            
            let result = PredictionResult(name: cleanName, confidence: confidenceScore, isDangerous: dangerous)
            completion(result)
        }
        
        // Handle Orientation
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        let handler = VNImageRequestHandler(ciImage: ciImage, orientation: orientation)
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("❌ Vision Request Failed: \(error)")
                completion(nil)
            }
        }
    }
}
