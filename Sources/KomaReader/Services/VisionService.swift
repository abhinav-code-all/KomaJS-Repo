import Foundation
import UIKit
import Vision

/// On-device Apple Vision OCR for raw manga/webtoon pages (no cloud API or paywall required).
public enum VisionService {
    public static func recognizeText(in image: UIImage, languages: [String] = ["ja-JP", "ko-KR", "en-US"]) async -> [String] {
        guard let cgImage = image.cgImage else { return [] }

        return await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = languages
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
                let observations = request.results ?? []
                return observations.compactMap { $0.topCandidates(1).first?.string }
            } catch {
                return []
            }
        }.value
    }
}
