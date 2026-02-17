import UIKit
import Foundation
/**
 
 
 S — Single Responsibility Principle (SRP)
 O — Open/Closed Principle (OCP)
 L — Liskov Substitution Principle (LSP)
 I — Interface Segregation Principle (ISP)
 D — Dependency Inversion Principle (DIP)
 
 actor Logger {
     let subsystem = "Auth"

     nonisolated func format(_ message: String) -> String {
         "[\(subsystem)] \(message)" // ❌ ERROR
     }
 }

 actor Logger {
     nonisolated let subsystem = "Auth"

     nonisolated func format(_ message: String) -> String {
         "[\(subsystem)] \(message)" // ✅
     }
 }

 Nonislodated usecase- 1. Protocol conformance, actor Cache: CustomStringConvertible {
     var items: [String] = []

     nonisolated var description: String {
         "Cache size: \(items.count)" // ❌ not allowed
     }
 }
 Swift also allows isolated parameters, usually in generic concurrency APIs.
 func withCounter(_ counter: isolated Counter) {
     counter.increment() // no await
 }
 The function is temporarily running inside counter’s isolation domain
 No await needed
 Caller must already be on the actor
 Usage- await withCounter(account)
 This is not the same as nonisolated.
 Concept    Isolated    Nonisolated
 Runs on actor executor    ✅    ❌
 Access actor state    ✅    ❌
 Requires await from outside    ✅    ❌
 Thread-safe by actor    ✅    ❌ (your responsibility)
 Typical use    Mutating state    Utilities, constants, protocol sync APIs

 @MainActor is just actor isolation, but the executor is the main thread.
 @MainActor
 class ViewModel {
     nonisolated func format(_ value: Int) -> String {
         "Value: \(value)"
     }
 }
 ✔ Callable without await
 ❌ Cannot touch UI or @MainActor state

 A type is Sendable if it’s safe to move across concurrency domains.


 actor A {
     nonisolated var value = NSMutableArray() // ❌ unsafe
 }

 Task.detached { Analytics stufff}
 Swift 5.7
 * Actor isolation mostly warnings
 * Many unsafe patterns compiled
 Swift 5.9+
 * Isolation rules are strictly enforced
 * Sendable checking is stronger
 * nonisolated misuse is caught earlier
 Swift 5.10+
 * Better diagnostics
 * Better inference for @MainActor
 * Fewer false positives, more correctness
 Actor isolation protects mutable state; nonisolated removes that protection and makes safety your responsibility.
 */


func fetchUser(url: URL) async throws -> String {
    let (data, _) = try await URLSession.shared.data(from: url)
    return try JSONDecoder().decode(String.self, from: data)
}

func fetchUser(id: String, completion: @escaping (Result<String, Error>) -> Void) {}

struct User: Sendable {
    let id: Int
    let name: String
}

// async await
func fetchUser2(id: String) async throws -> String {
    return try await withCheckedThrowingContinuation { continuation in
        fetchUser(id: id) { result in
            switch result {
            case .success(let user):
                continuation.resume(returning: user)
            case .failure(let error):
                continuation.resume(throwing: error)
            }
        }
    }
}
func fetchPosts(id: String) async throws -> [String] {
    return []
}

func testtt() async throws {
    async let (user, posts) = (fetchUser2(id: "1") , fetchPosts(id: "1"))
//    return try await (user, posts)
    
//    Detached task (not tied to parent context):
    Task.detached {
//        await doBackgroundWork()
    }
    
    func sim(a: Int) async -> Int{
        a*2
    }
    
    await withTaskGroup(of: Int.self) { group in
        for i in 1...5 {
            group.addTask {
                await sim(a: i)
            }
        }

        for await value in group {
            print(value)
        }
    }
//    Most closures passed into:
//
//    Task { }
//
//    Task.detached
//
//    withTaskGroup
//
//    Async APIs
//
//    …should be @Sendable.
    func performTask(action: @Sendable @escaping () -> Void) {
        Task {
            action()
        }
    }

    let message = "Hello" // Sendable
    performTask {
        print(message) // Valid: capturing a Sendable value
    }
    
    Task {
        for i in 0..<1_000_000 {
            try Task.checkCancellation()
            // OR  guard !Task.isCancelled else { return }
            // do some work
        }
    }
    var numbers: [Int] = []
    let queue = DispatchQueue(label: "numbers", attributes: .concurrent)
    queue.async(flags: .barrier) {
        numbers.append(1)
    }
    
    Task {
        do {
            for try await value in longRunningSequence() {
                print(value)
                try Task.checkCancellation()
                
            }
        } catch {
            print("Cancelled or error")
        }
    }
    
    Task {
        do {
            for try await value in throwingSequence() {
                print(value)
            }
        } catch {
            print("Error or cancelled:", error)
        }
    }
    
    Task {
        for await event in eventSequence() {
            print(event)
        }
    }
    
    // fire n forget
    Task.detached(priority: .background) {
//        await analytics.track("screen_opened")
    }
    
    let value = try await publisher.async()

}
/**
 1. Cancellation Awareness

 Task.isCancelled cooperates with parent cancellation

 onTermination prevents leaks

 2. Resource Cleanup

 Background task is explicitly cancelled

 No runaway loops after consumer exits

 3. Backpressure Handling

 AsyncStream suspends if consumer is slow

 Avoids memory buildup
 
 
 ❓ Why Timer is a concurrency trap?

 ➡️ Timer is tied to RunLoop
 ➡️ Can silently stop if thread changes
 ➡️ Apple prefers async/await for modern code
 */
func longRunningSequence() -> AsyncStream<Int> {
    AsyncStream { continuation in
        var count = 0
        
        let task = Task {
            while !Task.isCancelled {
                continuation.yield(count)
                count += 1
                
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            }
            
            continuation.finish()
        }
        
        continuation.onTermination = { @Sendable _ in
            task.cancel()
        }
    }
}

func throwingSequence() -> AsyncThrowingStream<Int, Error> {
    AsyncThrowingStream { continuation in
        var value = 0

        // Producer task that can throw
        let producer = Task {
            while !Task.isCancelled {
                continuation.yield(value)
                value += 1

                try await Task.sleep(nanoseconds: 500_000_000)

                if value == 5 {
                    throw URLError(.badServerResponse)
                }
            }
        }

        // Observe completion of the producer and finish the stream accordingly
        Task {
            do {
                _ = try await producer.value
                continuation.finish()
            } catch {
                // If the producer throws, propagate the error
                continuation.finish(throwing: error)
            }
        }

        continuation.onTermination = { _ in
            producer.cancel()
        }
    }
}

// Converting delegate-based APIs (CoreLocation, AVFoundation).
func delegateBackedSequence() -> AsyncStream<String> {
    AsyncStream { continuation in
        let service = EventService()
        
        service.onEvent = { event in
            continuation.yield(event)
        }
        
        service.onComplete = {
            continuation.finish()
        }
        
        continuation.onTermination = { _ in
            Task { @MainActor in
                await service.stop()
            }
        }
        
        service.start()
    }
}

//@MainActor
actor EventService {
    
    var onEvent: ((String) -> Void)?
    var onComplete: (() -> Void)?
    
    private var isRunning = false
    private var counter = 0
    private var timer: Timer?
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
        
            self.counter += 1
            self.onEvent?("Event \(self.counter)")
            
            if self.counter >= 5 {
                self.stop()
                self.onComplete?()
            }
        }
    }
    
    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}

func eventSequence() -> AsyncStream<String> {
    AsyncStream { continuation in
        let service = EventService()

        service.onEvent = { event in
            continuation.yield(event)
        }

        service.onComplete = {
            continuation.finish()
        }

        continuation.onTermination = { _ in
            // Bridge to actor context without making the builder async
            Task { @MainActor in
                await service.stop()
            }
        }

        // Start the service from within a Task to avoid making the builder async
        Task { @MainActor in
            await service.start()
        }
    }
}


//actor A {
//    var b: B?
//    func callB() {
//        Task { await b?.doSomething() } // OK
//    }
//}
//actor B {
//    var a: A?
//    func callA() { await a?.doSomething() } // potential deadlock if called synchronously
//}

/**
 If fetchData() internally tries to await MainActor, it can deadlock
 Common mistake: mixing Task {} with @MainActor synchronous code
 */
@MainActor
func updateUI() async throws {
    let value = try await fetchUser2(id: "") // synchronous blocking call inside async context
//    label.text = value
}

actor ImageCacheSafe {
    private var cache: [URL: UIImage] = [:]
    
    func get(_ url: URL) -> UIImage? {
        return cache[url]
    }
    
    func set(_ image: UIImage, for url: URL) {
        cache[url] = image
    }
}

final class ThreadSafeCounter: @unchecked Sendable {
    private var count = 0
    private let lock = NSLock()

    func increment() {
        lock.lock()
        count += 1
        lock.unlock()
    }
}

// Helper enum to handle different task results
enum TaskResult {
//        case approved(Bool)
    case user(String)
    case business(Bool)
}

func authenticateUser(email: String) async throws -> (user: String, businessSuccess: Bool) {
    try await withThrowingTaskGroup(of: TaskResult.self) { group in
        // Task 1: Fetch User Data & check expiry
        group.addTask {
            return .user("")
        }
        
        
        group.addTask {
            return .business(true)
        }
        
        var user: String = "nil"
        var businessSuccess = false
        
        for try await result in group {
            switch result {
                //                case .approved(let result):
                //                    approved = result
            case .user(let fetchedUser):
                user = fetchedUser
            case .business(let success):
                businessSuccess = success
            }
        }
        return (user, businessSuccess)
    }
}
        

struct DashboardData {
    let portfolio: String
    let prices: String
    let news: [String]
    let risk: String
}
struct API {
    func loadPortfolio() async throws -> String { return (try await apiCall()).base64EncodedString() }
    func loadPrices() async throws -> String {""}
    func loadNews() async throws -> [String] {[""]}
    func loadRisk() async throws -> String {""}
}

func loadDashboardData() async throws -> DashboardData {
    let api = API()
    return try await withThrowingTaskGroup(of: Any.self) { group in
        group.addTask { try await api.loadPortfolio() }
        group.addTask { try await api.loadPrices() }
        group.addTask { try await api.loadNews() }
        group.addTask { try await api.loadRisk() }

        var portfolio: String!
        var prices: String!
        var news: [String]!
        var risk: String!

        for try await value in group {
            switch value {
            case let v as String: portfolio = v
            case let v as String: prices = v
            case let v as [String]: news = v
            case let v as String: risk = v
            default: break
            }
        }

        return DashboardData(
            portfolio: portfolio,
            prices: prices,
            news: news,
            risk: risk
        )
    }
}


enum RequestContext {
    @TaskLocal static var authToken: String?
    @TaskLocal static var requestID: String?
}

func loadDashboard() async throws {
    try await RequestContext.$authToken.withValue("user_jwt_123") {
        try await RequestContext.$requestID.withValue(UUID().uuidString) {
            try await loadDashboardData()
        }
    }
}
func apiCall() async throws -> Data {
    let token = RequestContext.authToken
    let requestID = RequestContext.requestID
    
//    print("➡️ \(requestID ?? "-") with token \(token ?? "-")")
//    ...
    return .init()
}

func retrying<T>(
    times: Int = 3,
    delay: Duration = .seconds(1),
    operation: @escaping () async throws -> T
) async throws -> T {
    var currentDelay = delay

    for attempt in 1...times {
        do {
            try Task.checkCancellation()
            return try await operation()
        } catch {
            if attempt == times { throw error }
            try await Task.sleep(for: currentDelay)
            currentDelay *= 2
        }
    }
    fatalError()
}
import Combine
extension Publisher {
    func async() async throws -> Output {
        try await withCheckedThrowingContinuation { cont in
            var cancellable: AnyCancellable?
            cancellable = self.first().sink(
                receiveCompletion: { result in
                    if case .failure(let error) = result {
                        cont.resume(throwing: error)
                    }
                    cancellable?.cancel()
                },
                receiveValue: { value in
                    cont.resume(returning: value)
                }
            )
        }
    }
}

extension Publisher {

    func retryWithBackoff(
        retries: Int,
        initialDelay: TimeInterval = 1,
        scheduler: DispatchQueue = .global()
    ) -> AnyPublisher<Output, Failure> {

        self.catch { error -> AnyPublisher<Output, Failure> in
            guard retries > 0 else {
                return Fail(error: error).eraseToAnyPublisher()
            }

            let delay = initialDelay

            return Just(())
                .delay(for: .seconds(delay), scheduler: scheduler)
                .flatMap {
                    self.retryWithBackoff(
                        retries: retries - 1,
                        initialDelay: delay * 2,
                        scheduler: scheduler
                    )
                }
                .eraseToAnyPublisher()
        }
        .eraseToAnyPublisher()
    }
    
    func retryWithServerBackoff(
        retries: Int
    ) -> AnyPublisher<Output, Failure> {

        catch { error -> AnyPublisher<Output, Failure> in
            guard retries > 0 else {
                return Fail(error: error).eraseToAnyPublisher()
            }

            let delay = (error as? APIError)?.retryAfter ?? 2

            return Just(())
                .delay(for: .seconds(delay), scheduler: .global())
                .flatMap {
                    self.retryWithServerBackoff(retries: retries - 1)
                }
                .eraseToAnyPublisher()
        }
    }
}

func fetchTradeHistory() -> AnyPublisher<[String], Error> {
    
//    viewModel
//        .loadTrades()
//        .sink(...)
//        .store(in: &cancellables)
    
//    URLSession.shared
//        .dataTaskPublisher(for: "spiEndpoint")
////        .tryMap(validate)
//        .decode(type: [String].self, decoder: JSONDecoder())
//        .retryWithBackoff(retries: 4)
//        .eraseToAnyPublisher()
}

import XCTest
func fetchNumber(completion: @escaping (Int) -> Void) {
    DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
        completion(99)
    }
}

enum NetworkError: Error {
    case failed
}

func fetchNumber(shouldFail: Bool) async throws -> Int {
    if shouldFail {
        throw NetworkError.failed
    }
    return 7
}

import Testing

func sumAsync(a: Int, b: Int) async -> Int {
    a + b
}

//@Test
//func sumAsync_returnsCorrectResult() async {
//    let result = await sumAsync(a: 2, b: 3)
//    #expect(result == 5)
//}

func fetchNumber() async -> Int {
    try? await Task.sleep(nanoseconds: 100_000_000)
    return 42
}

//@Test
//func fetchNumber_returns42() async {
//    let value = await fetchNumber()
//    #expect(value == 42)
//}

final class CompletionHandlerTests: XCTestCase {

    func testFetchNumberCompletion() {
        let expectation = XCTestExpectation(description: "Fetch number")

        fetchNumber { value in
            XCTAssertEqual(value, 99)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }
    
    func testFetchNumberSuccess() async throws {
            let result = try await fetchNumber(shouldFail: false)
            XCTAssertEqual(result, 7)
        }

    func testFetchNumberFailure() async {
        do {
            _ = try await fetchNumber(shouldFail: true)
            XCTFail("Expected fetchNumber to throw")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
}


enum FetchError: Error {
    case failed
}

func fetchValue(shouldFail: Bool) async throws -> Int {
    if shouldFail {
        throw FetchError.failed
    }
    return 10
}


//@Test
//func fetchValue_success() async throws {
//    let value = try await fetchValue(shouldFail: false)
//    #expect(value == 10)
//}
//
//@Test
//func fetchValue_failure() async {
//    await #expect(throws: FetchError.self) {
//        try await fetchValue(shouldFail: true)
//    }
//}

// Parameterized
//@Test(arguments: [
//    (1, 2, 3),
//    (-1, -2, -3),
//    (0, 5, 5)
//])
//func sumAsync_parameterized(a: Int, b: Int, expected: Int) async {
//    let result = await sumAsync(a: a, b: b)
//    #expect(result == expected)
//}

/// “Compiler, trust me — I guarantee this type is safe to send across concurrency boundaries.”

//Swift stops checking thread safety for this type
//
//You assume full responsibility
//
//The compiler will not protect you from data races
final class Cache: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Data] = [:]

    func get(_ key: String) -> Data? {
        lock.lock()
        defer { lock.unlock() }
        return storage[key]
    }

    func set(_ value: Data, for key: String) {
        lock.lock()
        defer { lock.unlock() }
        storage[key] = value
    }
}
