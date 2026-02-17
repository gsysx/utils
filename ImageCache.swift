//
//  ImageCache.swift
//  tester
//
//  Created by G on 1/8/26.
//

import UIKit

final class ImageCache {
    static let shared = ImageCache()

    private let cache = ThreadSafeLRUCache<URL, UIImage>(capacity: 100)

    func image(for url: URL) -> UIImage? {
        cache.get(url)
    }

    func insert(_ image: UIImage, for url: URL) {
        cache.put(url, image)
    }
    
    func loadImage(from url: URL, imageView: UIImageView) {
        if let image = Self.shared.image(for: url) {
            imageView.image = image
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data,
                  let image = UIImage(data: data) else { return }

            Self.shared.insert(image, for: url)

            DispatchQueue.main.async {
                imageView.image = image
            }
        }.resume()
    }

}
