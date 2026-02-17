//
//  LRUCacheWithTTL.swift
//  tester
//
//  Created by G on 1/8/26.
//


//import OrderedCollections
import Foundation
import UIKit

final class ThreadSafeLRUCache<Key: Hashable, Value> {
    private let capacity: Int
    private var cache = OrderedDictionary<Key, Value>()
    private let ttl: TimeInterval

    private let queue = DispatchQueue(
        label: "com.lru.cache.queue",
        attributes: .concurrent
    )

    init(capacity: Int, ttl: TimeInterval = 100) {
        self.capacity = capacity
        self.ttl = ttl
    }

    func get(_ key: Key) -> Value? {
        queue.sync {
            guard let value = cache[key] else { return nil }

            // Move to most recently used
            cache.removeValue(forKey: key)
            cache[key] = value

            return value
        }
    }

    func put(_ key: Key, _ value: Value) {
        queue.async(flags: .barrier) {
            if self.cache[key] != nil {
                self.cache.removeValue(forKey: key)
            } else if self.cache.count == self.capacity {
                if let firstKey = self.cache.keys.first {
                    self.cache.removeValue(forKey: firstKey)
                }
            }
            self.cache[key] = value
        }
    }
}

final class LRUCacheWithTTL<Key: Hashable, Value> {
    private let capacity: Int
    private let ttl: TimeInterval
    private var cache = OrderedDictionary<Key, (value: Value, expiry: Date)>()

    init(capacity: Int, ttl: TimeInterval) {
        self.capacity = capacity
        self.ttl = ttl
    }

    func get(_ key: Key) -> Value? {
        guard let entry = cache[key] else { return nil }

        // Check expiration
        if entry.expiry < Date() {
            cache.removeValue(forKey: key)
            return nil
        }

        // Move to most recently used
        cache.removeValue(forKey: key)
        cache[key] = entry

        return entry.value
    }

    func put(_ key: Key, _ value: Value) {
        if cache[key] != nil {
            cache.removeValue(forKey: key)
        } else if cache.count == capacity {
            if let firstKey = cache.keys.first {
                cache.removeValue(forKey: firstKey)
            }
        }

        let expiry = Date().addingTimeInterval(ttl)
        cache[key] = (value, expiry)
    }
}
