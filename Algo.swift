import UIKit
import Foundation
import Playgrounds
//import Collections

import FoundationModels


// combinations---> dfs(start: i + 1) VS Permute dfs(i) with used/vistied array

// calculate/update global, but return local
 

//Find the smallest substring in s containing all characters of t.
func minWindow(_ s: String, _ t: String) -> String {
    let sArr = Array(s)
    var need = [Character: Int]()
    for c in t { need[c, default: 0] += 1 }

    var left = 0
    var missing = t.count
    var minLen = Int.max
    var start = 0

    for right in 0..<sArr.count {
        let c = sArr[right]
        if let count = need[c] {
            if count > 0 { missing -= 1 }
            need[c] = count - 1
        }

        while missing == 0 {
            if right - left + 1 < minLen {
                minLen = right - left + 1
                start = left
            }

            let lc = sArr[left]
            if let count = need[lc] {
                need[lc] = count + 1
                if count + 1 > 0 {
                    missing += 1
                }
            }
            left += 1
        }
    }

    return minLen == Int.max ? "" : String(sArr[start..<start + minLen])
}

let frequencies = Dictionary("abbbaigd".map { ($0, 1) }, uniquingKeysWith: +)

//Prefix Sum / Hashmap DP Problems
//var prefix = [0:1]
//var sum = 0
//var count = 0
//for num in nums {
//    sum += num
//    if let c = prefix[sum - k] { count += c }
//    prefix[sum, default:0] += 1
//}
//Arrays → iterate
//Trees → DFS
//Graphs → DFS/BFS

//DFS + Backtracking Problems
//var path = [Character]()
//var result = [[Character]]()
//func dfs(_ node: Node) {
//    if node.isWord { result.append(path) }
//    for (ch, child) in node.children {
//        path.append(ch)
//        dfs(child)
//        path.removeLast()
//    }
//}
//dfs(root)

//DP (Dynamic Programming)
//var dp = Array(repeating: 0, count: n+1)
//dp[0] = 1
//for coin in coins {
//    for i in coin...n {
//        dp[i] += dp[i - coin]
//    }
//}

// DFS but with Memoization to avoid exponential time complexit, n now its just polynomial
// Time = O(n * amount)
func change(_ amount: Int, _ coins: [Int]) -> Int {
    var memo = [String: Int]()

    func dfs(_ i: Int, _ remaining: Int) -> Int {
        if remaining == 0 { return 1 }
        if remaining < 0 || i == coins.count { return 0 }

        let key = "\(i),\(remaining)"
        if let val = memo[key] {
            return val
        }

        let take = dfs(i, remaining - coins[i])
        let skip = dfs(i + 1, remaining)

        memo[key] = take + skip
        return memo[key]!
    }

    return dfs(0, amount)
}

func changeBottomUp(_ amount: Int, _ coins: [Int]) -> Int {
    var dp = Array(repeating: 0, count: amount + 1)
    dp[0] = 1

    for coin in coins {
        if coin <= amount {
            for x in coin...amount {
                dp[x] += dp[x - coin]
            }
        }
    }
    return dp[amount]
}

func subarraysDivByK(_ nums: [Int], _ k: Int) -> Int {
        var prefixCount: [Int: Int] = [0: 1]
        var curSum = 0
        var result = 0

        for num in nums {
            curSum += num
            let mod = ((curSum % k) + k) % k
            result += prefixCount[mod, default: 0]
            prefixCount[mod, default: 0] += 1
        }

        return result
    }

// return all paths as oppose to how many ways like above
func combinationSum(_ coins: [Int], _ target: Int) -> [[Int]] {
    var res = [[Int]]()
    var path = [Int]()

    func backtrack(_ start: Int, _ total: Int) {
        if total == target {
            res.append(path)
            return
        }
        if total > target {
            return
        }

        for i in start..<coins.count {
            path.append(coins[i])
            backtrack(i, total + coins[i])
            path.removeLast()
        }
    }

    backtrack(0, 0)
    return res
}

func numDecodings(_ s: String) -> Int {
    let chars = Array(s)
    var memo = [Int: Int]()

    func dfs(_ i: Int) -> Int {
        if i == chars.count { return 1 }
        if chars[i] == "0" { return 0 }
        if let cached = memo[i] { return cached }

        var ways = dfs(i + 1)

        if i + 1 < chars.count {
            let val = Int(String(chars[i...i+1]))!
            if val <= 26 {
                ways += dfs(i + 2)
            }
        }

        memo[i] = ways
        return ways
    }

    return dfs(0)
}

func numDecodingsBottomUp(_ s: String) -> Int {
    let chars = Array(s)
    let n = chars.count
    if n == 0 { return 0 }

    var dp = Array(repeating: 0, count: n + 1)
    dp[n] = 1

    for i in stride(from: n - 1, through: 0, by: -1) {
        if chars[i] == "0" { continue }

        dp[i] = dp[i + 1]

        if i + 1 < n {
            let val = Int(String(chars[i...i+1]))!
            if val <= 26 {
                dp[i] += dp[i + 2]
            }
        }
    }
    return dp[0]
}

// knapsack- dp[w] = max(dp[w], dp[w-weight] + value)

// heaps
func topKFrequent(_ nums: [Int], _ k: Int) -> [Int] {
    var freq = [Int: Int]()
    for n in nums {
        freq[n, default: 0] += 1
    }

    var heap = Heap<(Int, Int)>(sort: { $0.1 < $1.1 })

    for (num, count) in freq {
        heap.push((num, count))
        if heap.count > k {
            heap.pop()
        }
    }

    return heap.arr.map { $0.0 }
}

struct MedianFinder {
    var left = Heap<Int>(sort: >)
    var right = Heap<Int>(sort: <)

    mutating func addNum(_ num: Int) {
        left.push(num)
        if let l = left.peek(), let r = right.peek(), l > r {
            right.push(left.pop()!)
        }
        if left.count > right.count + 1 {
            right.push(left.pop()!)
        }
        if right.count > left.count {
            left.push(right.pop()!)
        }
    }

    func findMedian() -> Double {
        if left.count > right.count {
            return Double(left.peek()!)
        }
        return (Double(left.peek()!) + Double(right.peek()!)) / 2.0
    }
}

// nlogk
// if it says closet, then opposite mx heap, and vice versa
//Return the k most frequent elements.
func topKFrequentBasic(_ nums: [Int], _ k: Int) -> [Int] {
    var frequency: [Int: Int] = [:]
    
    for num in nums {
        frequency[num, default: 0] += 1
    }
    
    let sortedFrequency: [(Int, Int)] = frequency.sorted { $0.value > $1.value }
    return sortedFrequency.filter { _, v in v == k }.map({$0.0})//(\.0) // $0 = \.
//    values.filter { $0 == k }
//    prefix(k).map(\.key)
}

func productExceptSelf(_ nums: [Int]) -> [Int] {
    var result = Array(repeating: 1, count: nums.count)

    var prefix = 1
    for i in 0..<nums.count {
        result[i] = prefix
        prefix *= nums[i]
    }

    var suffix = 1
    for i in stride(from: nums.count - 1, through: 0, by: -1) {
        result[i] *= suffix
        suffix *= nums[i]
    }

    return result
}

// store indicies
func lengthOfLongestSubstring(_ s: String) -> Int {
    let chars = Array(s)
    var lastSeen = [Character: Int]()
    var left = 0
    var maxLen = 0

    for right in 0..<chars.count {
        let c = chars[right]

        if let prevIndex = lastSeen[c], prevIndex >= left {
            left = prevIndex + 1
        }

        lastSeen[c] = right
        maxLen = max(maxLen, right - left + 1)
    }

    return maxLen
}

// store indicies
func lengthOfLongestSubstringTwoDistinct(_ s: String) -> Int {
    let arr = Array(s)
    var dict: [Character: Int] = [:] // char -> last index
    var left = 0
    var maxLength = 0

    for right in 0..<arr.count {
        dict[arr[right]] = right

        if dict.count > 2 {
            // Find the leftmost character
            if let minIndex = dict.values.min() {
                dict.removeValue(forKey: arr[minIndex])
                left = minIndex + 1
            }
        }

        maxLength = max(maxLength, right - left + 1)
    }

    return maxLength
}
// store freqe2
func lengthOfLongestSubstringKDistinct(_ s: String, _ k: Int) -> Int {
    if k == 0 || s.isEmpty { return 0 }

    let chars = Array(s)
    var freq = [Character: Int]()
    var left = 0
    var maxLen = 0

    for right in 0..<chars.count {
        freq[chars[right], default: 0] += 1

        while freq.count > k {
            let leftChar = chars[left]
            freq[leftChar]! -= 1
            if freq[leftChar] == 0 {
                freq.removeValue(forKey: leftChar)
            }
            left += 1
        }

        maxLen = max(maxLen, right - left + 1)
    }

    return maxLen
}


func starter() {
    let s = "ddsd "
    let c = Array(s)
    var characters = Array(s)
    var left = 0
    var right = characters.count - 1
    
    // while better than for
    while left < right {
        characters.swapAt(left, right)
        left += 1
        right -= 1
        if right == left {
            break
        } else { continue }
    }
    var frequency: [Character: Int] = [:]
    
    for char in s {
        // this
        frequency[char, default: 0] += 1
    }
    // example of higher order functions
    let b = c.map { $0.isLowercase }
    let a = c.filter { $0.isLowercase }
    let e = c.reduce(0) { partial, ch in
        partial + (ch.isNumber ? Int(String(ch))! : 0)
    }
    print(e)
    let g = c.compactMap { $0.isLowercase ? String($0) : nil }
    let f = c.flatMap { $0.isLowercase ? [String($0)] : [] }
    let e3 = c.compactMap { $0.wholeNumberValue }.reduce(0, +)
    
    let frequencies2: [Character: Int] = ["a", "b", "a", "c"].reduce(into: [:]) { result, value in
        result[value, default: 0] += 1
    }
}

func missingNumber(_ nums: [Int]) -> Int {
    let n = nums.count
    var result = n
    // Xor indices and numbers will leave last one, Or subtracying actul sum - expected n(n+1)/2
    for i in 0..<n {
        result ^= i
        result ^= nums[i]
    }
    
    return result
}

#Playground {
    starter()
}

class LRUCache{
    class LRUNode {
        let key: Int
        var value: Int
        var prev: LRUNode?
        var next: LRUNode?

        init(_ key: Int, _ value: Int) {
            self.key = key
            self.value = value
        }
    }
    
    private let capacity: Int
    private var cache = [Int: LRUNode]()
    
    private let head = LRUNode(0, 0) // dummy head
    private let tail = LRUNode(0, 0) // dummy tail
    
    init(_ capacity: Int) {
        self.capacity = capacity
        head.next = tail
        tail.prev = head
    }
    
    private func addToFront(_ node: LRUNode) {
        node.next = head.next
        node.prev = head
        head.next?.prev = node
        head.next = node
    }

    private func remove(_ node: LRUNode) {
        node.prev?.next = node.next
        node.next?.prev = node.prev
    }

    private func moveToFront(_ node: LRUNode) {
        remove(node)
        addToFront(node)
    }

    
    func get(_ key: Int) -> Int {
        guard let node = cache[key] else {
            return -1
        }
        moveToFront(node)
        return node.value
    }

    func put(_ key: Int, _ value: Int) {
        if let node = cache[key] {
            node.value = value
            moveToFront(node)
        } else {
            let newNode = LRUNode(key, value)
            cache[key] = newNode
            addToFront(newNode)

            if cache.count > capacity {
                if let lru = tail.prev, lru !== head {
                    remove(lru)
                    cache.removeValue(forKey: lru.key)
                }
            }
        }
    }
}

class Graph {
    private var adjacencyList: [Int: [Int]]
    private var visited: Set<Int>

    init() {
        self.adjacencyList = [:]
        self.visited = Set()
    }

    func addEdge(_ u: Int, _ v: Int) {
        adjacencyList[u, default: []].append(v)
        adjacencyList[v, default: []].append(u) // Since the graph is undirected
    }

    private func dfs(_ node: Int) {
        if visited.contains(node) {
            return
        }

        visited.insert(node)

        for neighbor in adjacencyList[node, default: []] {
            dfs(neighbor)
        }
    }

    func bfs(_ start: Int) {
        var queue = [start]
        visited.insert(start)

        while !queue.isEmpty {
            let node = queue.removeFirst()
            print(node) // Process the node

            for neighbor in adjacencyList[node, default: []] {
                if !visited.contains(neighbor) {
                    visited.insert(neighbor)
                    queue.append(neighbor)
                }
            }
        }
    }

    func countConnectedComponents() -> Int {
        var count = 0

        for node in adjacencyList.keys {
            if !visited.contains(node) {
                count += 1
                dfs(node)
            }
        }

        return count
    }
}

//// Example Usage
//let graph = Graph()
//graph.addEdge(0, 1)
//graph.addEdge(1, 2)
//graph.addEdge(3, 4)
//
//print("Number of connected components:", graph.countConnectedComponents()) // Output: 2
//
//var greeting = "Hello, playground"

func climbStairsMemo(_ n: Int, _ memo: inout [Int: Int]) -> Int {
    if n <= 2 { return n }
    if let result = memo[n] { return result }

    memo[n] = climbStairsMemo(n - 1, &memo) + climbStairsMemo(n - 2, &memo)
    return memo[n]!
}

func climbStairs(_ n: Int) -> Int {
    var memo = [Int: Int]()
    return climbStairsMemo(n, &memo)
}
//print(climbStairs(5)) // Output: 8

func validTreeDFS(_ n: Int, _ edges: [[Int]]) -> Bool {
    if edges.count != n - 1 { return false } // Tree must have n-1 edges

    // Build adjacency list
    var graph = [Int: [Int]]()
    for edge in edges {
        graph[edge[0], default: []].append(edge[1])
        graph[edge[1], default: []].append(edge[0])
    }

    var visited = Set<Int>()

    func dfs(_ node: Int, _ parent: Int) -> Bool {
        if visited.contains(node) {
            return false // Cycle detected
        }

        visited.insert(node)

        for neighbor in graph[node, default: []] {
            if neighbor == parent { continue } // Ignore the parent node in an undirected graph
            if !dfs(neighbor, node) {
                return false // Cycle detected in DFS traversal
            }
        }

        return true
    }

    // Ensure there are no cycles and all nodes are visited
    if !dfs(0, -1) { return false }

    return visited.count == n
}

func uniquePaths(_ m: Int, _ n: Int) -> Int {
    var dp = Array(repeating: Array(repeating: 1, count: n), count: m)

    for i in 1..<m {
        for j in 1..<n {
            dp[i][j] = dp[i - 1][j] + dp[i][j - 1]
        }
    }

    return dp[m - 1][n - 1]
}

func bubbleSort(_ array: [Int]) -> [Int] {
    var arr = array
    let n = arr.count
    for i in 0..<n {
        for j in 0..<(n - i - 1) {
            if arr[j] > arr[j + 1] {
                arr.swapAt(j, j + 1)
            }
        }
    }
    return arr
}

func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
    var dict = [Int: Int]()
    for (index, num) in nums.enumerated() {
        let complement = target - num
        if let complementIndex = dict[complement] {
            return [complementIndex, index]
        }
        dict[num] = index
    }
    return []
}

func isPalindrome(_ s: String) -> Bool {
    let filteredString = s.lowercased().filter { $0.isLetter || $0.isNumber }
    return filteredString == String(filteredString.reversed())
}

class trie {
    class TrieNode {
        var children: [Character: TrieNode] = [:]
        var isEndOfWord: Bool = false
        var word: String? = nil
    }

    private let root: TrieNode

    init() {
        root = TrieNode()
    }

    func insert(_ word: String) {
        var currentNode = root
        for char in word {
            if currentNode.children[char] == nil {
                currentNode.children[char] = TrieNode()
            }
            currentNode = currentNode.children[char]!
        }
        currentNode.isEndOfWord = true
    }

    func search(_ word: String) -> Bool {
        var currentNode = root
        for char in word {
            guard let nextNode = currentNode.children[char] else { return false }
            currentNode = nextNode
        }
        return currentNode.isEndOfWord
    }
    
    // DFS
    func getAllWords(prefix: String = "") -> [String] {
        var results: [String] = []
        func dfs(_ node: TrieNode, _ currentWord: String) {
            if node.isEndOfWord {
                results.append(currentWord)
            }
            for (char, nextNode) in node.children {
                dfs(nextNode, currentWord + String(char))
            }
        }
        dfs(root, prefix)
        return results
    }
    // more efficient - backtracking
    func getAllWords() -> [String] {
        var result = [String]()
        var path = [Character]()

        func dfs(_ node: TrieNode) {
            if node.isEndOfWord {
                result.append(String(path))
            }
            for (ch, child) in node.children {
                path.append(ch)
                dfs(child)
                path.removeLast()
            }
        }

        dfs(root)
        return result
    }
    
    func buildTrie(_ words: [String]) -> TrieNode {
        let root = TrieNode()
        
        for word in words {
            var node = root
            for ch in word {
                if node.children[ch] == nil {
                    node.children[ch] = TrieNode()
                }
                node = node.children[ch]!
            }
            node.word = word
        }
        
        return root
    }

    func findWordWordSearchII(_ board: [[Character]], _ words: [String]) -> [String] {
        let root = buildTrie(words)
        var board = board
        let rows = board.count
        let cols = board[0].count
        var result = [String]()
        
        func dfs(_ r: Int, _ c: Int, _ node: TrieNode) {
            let ch = board[r][c]
            guard let nextNode = node.children[ch] else { return }
            
            // Found a word
            if let foundWord = nextNode.word {
                result.append(foundWord)
                nextNode.word = nil // prevent duplicates
            }
            
            // Mark visited
            board[r][c] = "#"
            
            let directions = [(1,0), (-1,0), (0,1), (0,-1)]
            for (dr, dc) in directions {
                let nr = r + dr, nc = c + dc
                if nr >= 0, nc >= 0, nr < rows, nc < cols,
                   board[nr][nc] != "#" {
                    dfs(nr, nc, nextNode)
                }
            }
            
            // Backtrack
            board[r][c] = ch
            
            // Optional pruning
            if nextNode.children.isEmpty {
                node.children[ch] = nil
            }
        }
        
        for r in 0..<rows {
            for c in 0..<cols {
                dfs(r, c, root)
            }
        }
        
        return result
    }

}

class TreeNode {
    var value: Int
    var children: [TreeNode]

   init(value: Int) {
        self.value = value
        self.children = []
    }

}

class Tree {
    var root: TreeNode?

    init(root: TreeNode?) {
        self.root = root
    }

    func addChild(parent: TreeNode, child: TreeNode) {
        parent.children.append(child)
    }
    
    func levelordertraversal(node: TreeNode?) {
        guard let node = node else { return }
        var queue: [TreeNode] = [node]
        while !queue.isEmpty {
            let currentNode = queue.removeFirst()
            print(currentNode.value)
            for child in currentNode.children {
                queue.append(child)
            }
        }
    }
    
    func bfs(node: TreeNode?) {
        guard let node = node else { return }
        var queue = [node]
        while !queue.isEmpty {
            let currentNode = queue.removeFirst()
            print(currentNode.value)
            queue.append(contentsOf: currentNode.children)
        }
    }

    func lowestcommonancestor(root: TreeNode?, a: TreeNode, b: TreeNode) -> TreeNode? {
        guard let root else { return nil }
        if root === a || root === b {
            return root
        }
        var left: TreeNode?
        var right: TreeNode?
        left = lowestcommonancestor(root: root.children.first, a: a, b: b)
        right = lowestcommonancestor(root: root.children.last, a: a, b: b)
        if left != nil && right != nil {
            return root
        }
        return left ?? right
    }

    func dfstraverse(node: TreeNode?) {
        guard let node = node else { return }
        print(node.value)
        for child in node.children {
            dfstraverse(node: child)
        }
    }

    func findMaxDepth(node: TreeNode?) -> Int {
        guard let node = node else { return 0 }
        var maxDepth = 0
        for child in node.children {
            maxDepth = max(maxDepth, findMaxDepth(node: child))
        }
        return maxDepth + 1
    }

    func findMinDepth(node: TreeNode?) -> Int {
        guard let node = node else { return 0 }
        if node.children.isEmpty {
            return 1
        }
        var minDepth = Int.max
        for child in node.children {
            minDepth = min(minDepth, findMinDepth(node: child))
        }
        return minDepth + 1
    }

    func findMaxValue(node: TreeNode?) -> Int? {
        guard let node = node else { return nil }
        var maxValue = node.value
        for child in node.children {
            if let childMaxValue = findMaxValue(node: child) {
                maxValue = max(maxValue, childMaxValue)
            }
        }
        return maxValue
    }
    
    // some more functions to traverse the tree
    func dfs(node: TreeNode?) {
        guard let node = node else { return }
        print(node.value)
        for child in node.children {
            dfs(node: child)
        }
    }

  
}

class ListNode {
    var val: Int
    var next: ListNode?
    init(_ val: Int) {
        self.val = val
        self.next = nil
    }

    static func loop(_ head: ListNode?) -> Bool {
        var slow = head
        var fast = head

        while fast != nil && fast?.next != nil {
            slow = slow?.next
            fast = fast?.next?.next

            if slow === fast {
                return true // Cycle detected
            }
        }
        return false // No cycle
    }

}

class BinaryTreeNode: Hashable {
    static func == (lhs: BinaryTreeNode, rhs: BinaryTreeNode) -> Bool {
        lhs.left === rhs.left && lhs.right === rhs.right && lhs.val == rhs.val
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    var val: Int
    var id = UUID()
    var left: BinaryTreeNode?
    var right: BinaryTreeNode?
    init(_ val: Int) {
        self.val = val
    }

   static func height(_ root: BinaryTreeNode?) -> Int {
        guard let root = root else { return 0 }

        let leftHeight = height(root.left)
        if leftHeight == -1 { return -1 } // Left subtree is unbalanced

        let rightHeight = height(root.right)
        if rightHeight == -1 { return -1 } // Right subtree is unbalanced

        if abs(leftHeight - rightHeight) > 1 {
            return -1 // Current node is unbalanced
        }

        return max(leftHeight, rightHeight) + 1 // Return the height of the current node
    }

    static func isBalanced(_ root: BinaryTreeNode?) -> Bool {
        return height(root) != -1
    }
}

// min coins to make amt
func coinChange(_ coins: [Int], _ amount: Int) -> Int {
    var dp = Array(repeating: amount + 1, count: amount + 1)
    dp[0] = 0

    for a in 1...amount {
        for coin in coins {
            if coin <= a {
                dp[a] = min(dp[a], dp[a-coin] + 1)
            }
        }
    }
    return dp[amount] > amount ? -1 : dp[amount]
}

// How many ways can you make amount using unlimited coins?// combinations
func change2(_ amount: Int, _ coins: [Int]) -> Int {
    var dp = Array(repeating: 0, count: amount + 1)
    dp[0] = 1

    for coin in coins {
        for a in coin...amount {
            dp[a] += dp[a - coin]
        }
    }

    return dp[amount]
}

// permutations
func coinCombinations(_ coins: [Int], _ amount: Int) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()

    func backtrack(_ start: Int, _ remaining: Int) {
        if remaining == 0 {
            result.append(path)
            return
        }
        if remaining < 0 { return }

        for i in start..<coins.count {
            path.append(coins[i])
            backtrack(i, remaining - coins[i]) // reuse allowed
            path.removeLast()
        }
    }

    backtrack(0, amount)
    return result
}

func lcs(_ text1: String, _ text2: String) -> Int {
    let m = text1.count, n = text2.count
    var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)
    let s1 = Array(text1), s2 = Array(text2)

    for i in 1...m {
        for j in 1...n {
            if s1[i-1] == s2[j-1] {
                dp[i][j] = dp[i-1][j-1] + 1
            } else {
                dp[i][j] = max(dp[i-1][j], dp[i][j-1])
            }
        }
    }
    return dp[m][n]
}

class GraphNode: Identifiable, Hashable {
    static func == (lhs: GraphNode, rhs: GraphNode) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    let id = UUID()
    var val: Int
    var neighbors: [GraphNode]
    init(_ val: Int, neighbors: [GraphNode] = []) {
        self.val = val
        self.neighbors = neighbors
    }
}

func cloneGraph(_ node: GraphNode?) -> GraphNode? {
    guard let node = node else { return nil }
    var visited = [ObjectIdentifier: GraphNode]()
    func dfs(_ node: GraphNode) -> GraphNode {
        let id = ObjectIdentifier(node)
        if let cloned = visited[id] {
            return cloned
        }
        let clone = GraphNode(node.val)
        visited[id] = clone
        for neighbor in node.neighbors {
            clone.neighbors.append(dfs(neighbor))
        }
        return clone
    }
    return dfs(node)
}

// shortest path for tree or graphs- BFS
func shortestPath(_ start: GraphNode, _ end: GraphNode) -> Int {
    var visited: Set<GraphNode> = [start]
    var queue: [(node: GraphNode, dist: Int)] = [(start, 0)]
    
    while !queue.isEmpty {
        let (node, dist) = queue.removeFirst()
        
        if node === end { return dist }
        
        for neighbor in node.neighbors {
            if !visited.contains(neighbor) {
                visited.insert(neighbor)
                queue.append((neighbor, dist + 1))
            }
        }
    }
    
    return -1
}

func shortestDistancesGraph(_ n: Int, _ edges: [[Int]], _ start: Int) -> [Int] {
    var graph = Array(repeating: [Int](), count: n)
    for edge in edges {
        graph[edge[0]].append(edge[1])
        graph[edge[1]].append(edge[0]) // undirected
    }
    
    var dist = Array(repeating: -1, count: n)
    var queue: [Int] = [start]
    dist[start] = 0
    
    while !queue.isEmpty {
        let node = queue.removeFirst()
        for nei in graph[node] {
            if dist[nei] == -1 {
                dist[nei] = dist[node] + 1
                queue.append(nei)
            }
        }
    }
    
    return dist
}

func intervalIntersection(_ A: [[Int]], _ B: [[Int]]) -> [[Int]] {
    var i = 0, j = 0
    var result = [[Int]]()

    while i < A.count && j < B.count {
        let start = max(A[i][0], B[j][0])
        let end = min(A[i][1], B[j][1])

        if start <= end {
            result.append([start, end])
        }

        if A[i][1] < B[j][1] {
            i += 1
        } else {
            j += 1
        }
    }
    return result
}

// can finish
func canFinishCourses(_ numCourses: Int, _ prerequisites: [[Int]]) -> Bool {
    var graph = [[Int]](repeating: [], count: numCourses)
    for pair in prerequisites {
        // pair[0] depends on pair[1]: edge pair[1] -> pair[0]
        graph[pair[1]].append(pair[0])
    }

    // 0 = unvisited, 1 = visiting, 2 = visited
    var state = [Int](repeating: 0, count: numCourses)

    func hasCycle(_ node: Int) -> Bool {
        if state[node] == 1 { return true }   // back edge -> cycle
        if state[node] == 2 { return false }  // already checked, no cycle from here

        state[node] = 1 // mark as visiting
        for neighbor in graph[node] {
            if hasCycle(neighbor) { return true }
        }
        state[node] = 2 // done
        return false
    }

    for v in 0..<numCourses {
        if state[v] == 0 {
            if hasCycle(v) { return false }
        }
    }

    return true
}

// VS courses actual path
func canFinishCourseAndfindOrderTOPOLOGICAL(_ numCourses: Int, _ prerequisites: [[Int]]) -> [Int] {
    var graph = Array(repeating: [Int](), count: numCourses)
    var indegree = Array(repeating: 0, count: numCourses)

    for p in prerequisites {
        let course = p[0]
        let prereq = p[1]
        graph[prereq].append(course)
        indegree[course] += 1
    }

    var heap = Heap<Int>(sort: <)
    for i in 0..<numCourses {
        if indegree[i] == 0 {
            heap.push(i)
        }
    }

    var order = [Int]()

    while let course = heap.pop() {
        order.append(course)
        for next in graph[course] {
            indegree[next] -= 1
            if indegree[next] == 0 {
                heap.push(next)
            }
        }
    }

    return order.count == numCourses ? order : []
}

// prefix sum
// Given an array of integers, return the total number of continuous subarrays whose sum equals k.
func subarraySum(_ nums: [Int], _ k: Int) -> Int {
    var prefixCount = [0: 1]
    var sum = 0
    var result = 0

    for num in nums {
        sum += num
        if let count = prefixCount[sum - k] {
            result += count
        }
        prefixCount[sum, default: 0] += 1
    }

    return result
}

func longestZeroSumSubarray(_ nums: [Int]) -> Int {
    var prefixIndex: [Int: Int] = [0: -1]
    var curSum = 0
    var maxLen = 0
    
    for i in 0..<nums.count {
        curSum += nums[i]
        
        if let prevIndex = prefixIndex[curSum] {
            maxLen = max(maxLen, i - prevIndex)
        } else {
            prefixIndex[curSum] = i
        }
    }
    
    return maxLen
}

class BinaryTree {
    var val: Int
    var left: BinaryTree?
    var right: BinaryTree?
    
    init(_ value: Int) {
        self.val = value
    }
}

//local is one path, n global is any paths
func maxPathSumtree(_ root: BinaryTree?) -> Int {
    var maxSum = Int.min
    _ = dfs(root)
    func dfs(_ node: BinaryTree?) -> Int {
        guard let node = node else { return 0 }
        
        // Max gain from left and right; drop negative paths
        let leftGain = max(dfs(node.left), 0)
        let rightGain = max(dfs(node.right), 0)
        
        // Path that splits at this node
        let currentPath = node.val + leftGain + rightGain
        maxSum = max(maxSum, currentPath)
        
        // Return one-sided path
        return node.val + max(leftGain, rightGain)
    }
    
    return maxSum
}

// no of paths- dfs
func pathSumTree(_ root: TreeNode?, _ targetSum: Int) -> Int {
    var prefix = [0: 1]
    var result = 0

    func dfs(_ node: TreeNode?, _ currSum: Int) {
        guard let node = node else { return }

        let newSum = currSum + node.value
        result += prefix[newSum - targetSum, default: 0]

        prefix[newSum, default: 0] += 1
        dfs(node.children.first, newSum)
        dfs(node.children.last, newSum)
        prefix[newSum]! -= 1
    }

    dfs(root, 0)
    return result
}

// actual paths
func pathSumTree(_ root: TreeNode?, _ targetSum: Int) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()

    func backtrack(_ node: TreeNode?, _ sum: Int) {
        guard let node = node else { return }

        path.append(node.value)
        let left = node.children.first
        let right = node.children.last

        if left == nil && right == nil && sum + node.value == targetSum {
            result.append(path)
        } else {
            backtrack(left, sum + node.value)
            backtrack(right, sum + node.value)
        }

        path.removeLast() // BACKTRACK
    }

    backtrack(root, 0)
    return result
}

func subsets(_ nums: [Int]) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()

    func backtrack(_ start: Int) {
        result.append(path)

        for i in start..<nums.count {
            path.append(nums[i])
            backtrack(i + 1)
            path.removeLast()
        }
    }

    backtrack(0)
    return result
}

// baxktracks
// Find combinations where numbers sum to target (reuse allowed).
func combinationSum0(_ candidates: [Int], _ target: Int) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()

    func backtrack(_ start: Int, _ remaining: Int) {
        if remaining == 0 {
            result.append(path)
            return
        }
        if remaining < 0 { return }

        for i in start..<candidates.count {
            path.append(candidates[i])
            backtrack(i, remaining - candidates[i])
            path.removeLast()
        }
    }

    backtrack(0, target)
    return result
}

func combinationSum2(_ candidates: [Int], _ target: Int) -> [[Int]] {
    let candidates = candidates.sorted()
    var result = [[Int]]()
    var path = [Int]()
    
    func backtrack(_ start: Int, _ remaining: Int) {
        if remaining == 0 {
            result.append(path)
            return
        }
        if remaining < 0 { return }
        
        for i in start..<candidates.count {
            if i > start && candidates[i] == candidates[i - 1] {
                continue // skip duplicates
            }
            path.append(candidates[i])
            backtrack(i + 1, remaining - candidates[i]) // move forward
            path.removeLast()
        }
    }
    
    backtrack(0, target)
    return result
}

func combinationSum3(_ k: Int, _ n: Int) -> [[Int]] {
       var result = [[Int]]()
       var path = [Int]()
       
       func backtrack(_ start: Int, _ remaining: Int) {
           if path.count == k {
               if remaining == 0 {
                   result.append(path)
               }
               return
           }
           if remaining < 0 { return }
           
           for i in start...n {
               path.append(i)
               backtrack(i + 1, remaining - i)
               path.removeLast()
           }
       }
       
       backtrack(1, n)
       return result
   }

func permute(_ nums: [Int]) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()
    var used = Array(repeating: false, count: nums.count)

    func backtrack() {
        if path.count == nums.count {
            result.append(path)
            return
        }

        for i in 0..<nums.count {
            if used[i] { continue }

            used[i] = true
            path.append(nums[i])
            backtrack()
            path.removeLast()
            used[i] = false
        }
    }

    backtrack()
    return result
}

func wordexists(_ board: [[Character]], _ word: String) -> Bool {
    let rows = board.count, cols = board[0].count
    let wordArr = Array(word)
    var board = board

    func dfs(_ r: Int, _ c: Int, _ idx: Int) -> Bool {
        if idx == wordArr.count { return true }
        if r < 0 || c < 0 || r >= rows || c >= cols ||
           board[r][c] != wordArr[idx] {
            return false
        }

        let temp = board[r][c]
        board[r][c] = "#"

        let found = dfs(r+1, c, idx+1) ||
                    dfs(r-1, c, idx+1) ||
                    dfs(r, c+1, idx+1) ||
                    dfs(r, c-1, idx+1)

        board[r][c] = temp // BACKTRACK
        return found
    }

    for r in 0..<rows {
        for c in 0..<cols {
            if dfs(r, c, 0) { return true }
        }
    }
    return false
}

func climbStairsAllWays(_ n: Int) -> [[Int]] {
    var result = [[Int]]()
    var path = [Int]()

    func backtrack(_ remaining: Int) {
        if remaining == 0 {
            result.append(path)
            return
        }
        if remaining < 0 { return }

        path.append(1)
        backtrack(remaining - 1)
        path.removeLast()

        path.append(2)
        backtrack(remaining - 2)
        path.removeLast()
    }

    backtrack(n)
    return result
}

// dp memo
func climbStairs2(_ n: Int) -> Int {
    var memo = [Int: Int]()
    func dfs(_ n: Int) -> Int {
        if n <= 1 { return 1 }
        if let v = memo[n] { return v }
        memo[n] = dfs(n-1) + dfs(n-2)
        return memo[n]!
    }
    return dfs(n)
}

func fib(_ n: Int) -> Int {
    var memo = [Int: Int]()
    func dfs(_ n: Int) -> Int {
        if n <= 1 { return n }
        if let v = memo[n] { return v }
        memo[n] = dfs(n-1) + dfs(n-2)
        return memo[n]!
    }
    return dfs(n)
}

func searchInRotatedSortedArray(_ nums: [Int], _ target: Int) -> Int {
    var l = 0, r = nums.count - 1
    
    while l <= r {
        let mid = (l + r) / 2
        if nums[mid] == target { return mid }
        
        if nums[l] <= nums[mid] {
            if nums[l] <= target && target < nums[mid] {
                r = mid - 1
            } else {
                l = mid + 1
            }
        } else {
            if nums[mid] < target && target <= nums[r] {
                l = mid + 1
            } else {
                r = mid - 1
            }
        }
    }
    return -1
}

// most water in container
func maxArea(_ height: [Int]) -> Int {
    var l = 0, r = height.count - 1
    var maxArea = 0
    
    while l < r {
        let width = r - l
        let h = min(height[l], height[r])
        let area = width * h
        maxArea = max(maxArea, area)
        l += 1
        r -= 1
    }
}
// House robber problem is
func rob(_ nums: [Int]) -> Int {
    var prev1 = 0, prev2 = 0
    for num in nums {
        let temp = prev1
        prev1 = max(prev2 + num, prev1)
        prev2 = temp
    }
    return prev1
}

func isPalindrome1(_ text: String) -> Bool {
    let chars = Array(text.lowercased())
    var left = 0
    var right = chars.count - 1

    while left < right {
        if chars[left] != chars[right] {
            return false
        }
        left += 1
        right -= 1
    }
    return true
}

// “DFS is the traversal, backtracking explores decision trees, and DP collapses repeated states into a cache.”

// dp
//Phrase    Meaning
//“Maximum / minimum”    Optimization
//“Number of ways”    Counting
//“Can you reach”    Boolean DP
//“Longest / shortest”    Sequence DP
//“Repeated decisions”    Overlap

//| Goal                        | Technique               |
//| --------------------------- | ----------------------- |
//| Visit nodes                 | DFS                     |
//| Find one valid solution     | DFS                     |
//| Generate all solutions      | Backtracking            |
//| Count solutions             | DP                      |
//| Optimize value              | DP                      |
//| Tree with parent dependency | Tree DP                 |
//| Tree with path dependency   | Backtracking + DP trick |

//
//| Problem             | Technique    | Why         |
//| ------------------- | ------------ | ----------- |
//| Subarray Sum = K    | Prefix DP    | No choices  |
//| All subarrays       | Brute force  | Enumeration |
//| Count stair ways    | DP           | Overlap     |
//| List stair ways     | Backtracking | Enumerate   |
//| Optimize stair cost | DP           | Min/Max     |

struct Heap<T> {
    var arr = [T]()
    let priority: (T, T) -> Bool
    
    init(sort: @escaping (T, T) -> Bool) {
        self.priority = sort
    }
    
    var count: Int {
        arr.count
    }
    
    mutating func push(_ x: T) {
        arr.append(x)
        siftUp(arr.count - 1)
    }
    
    mutating func pop() -> T? {
        guard !arr.isEmpty else { return nil }
        arr.swapAt(0, arr.count - 1)
        let val = arr.removeLast()
        siftDown(0)
        return val
    }
    
    func peek() -> T? { arr.first }
    
    mutating func siftUp(_ i: Int) {
        var child = i
        while child > 0 {
            let parent = (child - 1) / 2
            if priority(arr[child], arr[parent]) {
                arr.swapAt(child, parent)
                child = parent
            } else { break }
        }
    }
    
    mutating func siftDown(_ i: Int) {
        var parent = i
        while true {
            let left = parent * 2 + 1
            let right = left + 1
            var candidate = parent
            
            if left < arr.count && priority(arr[left], arr[candidate]) {
                candidate = left
            }
            if right < arr.count && priority(arr[right], arr[candidate]) {
                candidate = right
            }
            if candidate == parent { break }
            arr.swapAt(parent, candidate)
            parent = candidate
        }
    }
}

func findKthLargest(_ nums: [Int], _ k: Int) -> Int {
    var heap = Heap<Int>(sort: <)
    
    for num in nums {
        heap.push(num)
        if heap.arr.count > k {
            heap.pop()
        }
    }
    return heap.peek()!
}
//let frequencies = Dictionary(nums.map { ($0, 1)}, uniquingKeysWith: +)
func topKFrequentUsingHeaps(_ nums: [Int], _ k: Int) -> [Int] {
    var freq = [Int: Int]()
    _ = nums.map {
        freq[$0, default: 0] += 1
    }
    var heap = Heap<(Int, Int)>(sort: { $0.1 < $1.1 })
    
    for (num, count) in freq {
        heap.push((num, count))
        if heap.arr.count > k {
            _ = heap.pop()
        }
    }
    
    return heap.arr.map { $0.0 }
}

// stacks
func nextGreaterElements(_ nums: [Int]) -> [Int] {
    let n = nums.count
    var result = Array(repeating: -1, count: n)
    var stack: [Int] = [] // stack of indices
    
    for i in 0..<n {
        while let last = stack.last, nums[last] < nums[i] {
            result[last] = nums[i]
            stack.removeLast()
        }
        stack.append(i)
    }
    
    return result
}

func dailyTemperatures(_ temperatures: [Int]) -> [Int] {
    var res = Array(repeating: 0, count: temperatures.count)
    var stack = [Int]() // stores indices
    
    for i in 0..<temperatures.count {
        while let last = stack.last, temperatures[i] > temperatures[last] {
            res[last] = i - last
            stack.removeLast()
        }
        stack.append(i)
    }
    return res
}

//Heaps are used when you need:
//Fast access to minimum or maximum element
//Efficient priority-based processing
//Guaranteed logarithmic insertion and deletion

//| Relationship | Formula       |
//| ------------ | ------------- |
//| Parent       | `(i - 1) / 2` |
//| Left child   | `2i + 1`      |
//| Right child  | `2i + 2`      |
//Heap Property
//
//Min Heap: Parent ≤ Children
//
//Max Heap: Parent ≥ Children

//Insert (Heapify Up)Add element at end Compare with parent Swap until heap property satisfied Delete Root (Heapify Down) Replace root with last element Remove last element
//Swap with smaller/larger child until ordered

//| Signal in Problem   | Pattern         |
//| ------------------- | --------------- |
//| contiguous subarray | sliding window  |
//| sorted              | binary search   |
//| all combinations    | backtracking    |
//| next greater        | monotonic stack |
//| grid                | DFS/BFS         |
//| max/min k           | heap            |
//| count subarrays     | prefix sum      |
//| optimal decision    | DP              |


//dp[x] = number of ways to form sum x
//dp[0] = 1
//
//for x in range(1, target+1):
//    for n in nums:
//        if x - n >= 0:
//            dp[x] += dp[x - n]

//1. Am I counting / optimizing?
//   → Yes → DP likely
//
//2. Can I describe the problem using a small state?
//   → Yes → DP
//
//3. Do multiple paths lead to the same state?
//   → Yes → DP
//
//4. Do I need to print all solutions?
//   → Yes → Backtracking
//
//5. Is the constraint small and branching limited?
//   → Yes → Backtracking

// Select maximum number of non-overlapping meetings.
func maxMeetings(_ intervals: [[Int]]) -> Int {
    var heap = Heap<[Int]>(sort: { $0[1] < $1[1] }) // Min end time

    for interval in intervals {
        heap.push(interval)
    }

    var count = 0
    var lastEnd = -1

    while let meeting = heap.pop() {
        if meeting[0] >= lastEnd {
            count += 1
            lastEnd = meeting[1]
        }
    }
    return count
}

func maxMeetingsNoHeap(_ intervals: [[Int]]) -> Int {
    if intervals.isEmpty { return 0 }

    let sorted = intervals.sorted { $0[1] < $1[1] }

    var count = 1
    var lastEnd = sorted[0][1]

    for i in 1..<sorted.count {
        if sorted[i][0] >= lastEnd {
            count += 1
            lastEnd = sorted[i][1]
        }
    }

    return count
}

func minMeetingRooms(_ intervals: [[Int]]) -> Int {
    let intervals = intervals.sorted { $0[0] < $1[0] }
    var heap = Heap<Int>(sort: <) // Min heap of end times

    for meeting in intervals {
        let start = meeting[0]
        let end = meeting[1]

        if let earliestEnd = heap.peek(), earliestEnd <= start {
            _ = heap.pop()
        }
        heap.push(end)
    }
    return heap.count
}

func minMeetingRoomsNoHeap(_ intervals: [[Int]]) -> Int {
    if intervals.isEmpty { return 0 }

    var starts = intervals.map { $0[0] }
    var ends = intervals.map { $0[1] }

    starts.sort()
    ends.sort()

    var s = 0, e = 0
    var rooms = 0
    var maxRooms = 0

    while s < starts.count {
        if starts[s] < ends[e] {
            rooms += 1
            maxRooms = max(maxRooms, rooms)
            s += 1
        } else {
            rooms -= 1
            e += 1
        }
    }

    return maxRooms
}

func mergeKLists(_ lists: [ListNode?]) -> ListNode? {
    var heap = Heap<ListNode>(sort: { $0.val < $1.val })

    for node in lists {
        if let node = node {
            heap.push(node)
        }
    }

    let dummy = ListNode(0)
    var current = dummy

    while let node = heap.pop() {
        current.next = node
        current = node
        if let next = node.next {
            heap.push(next)
        }
    }
    return dummy.next
}

//Each task needs n cooldown between same tasks.

//Return minimum time to finish all tasks.
//["A","A","A","B","B","B"], n = 2
//You want to execute the most frequent task first

func longestPalindromicSubstring(_ s: String) -> String {
    let chars = Array(s)
    let n = chars.count
    if n < 2 { return s }

    var start = 0
    var maxLen = 1

    func expand(_ left: Int, _ right: Int) {
        var l = left
        var r = right

        while l >= 0 && r < n && chars[l] == chars[r] {
            l -= 1
            r += 1
        }

        let length = r - l - 1
        if length > maxLen {
            maxLen = length
            start = l + 1
        }
    }

    for i in 0..<n {
        // odd-length palindrome
        expand(i, i)
        // even-length palindrome
        expand(i, i + 1)
    }

    return String(chars[start..<start + maxLen])
}

func isValidParenthesis(_ s: String) -> Bool {
    let pairs: [Character: Character] = [
        ")": "(",
        "]": "[",
        "}": "{"
    ]

    var stack = [Character]()

    for ch in s {
        if let expectedOpen = pairs[ch] {
            // closing bracket
            if stack.isEmpty || stack.removeLast() != expectedOpen {
                return false
            }
        } else {
            // opening bracket
            stack.append(ch)
        }
    }

    return stack.isEmpty
}

func reverseList(_ head: ListNode?) -> ListNode? {
    var prev: ListNode? = nil
    var current = head

    while current != nil {
        let nextTemp = current?.next
        current?.next = prev
        prev = current
        current = nextTemp
    }

    return prev
}

func reverseBetween(_ head: ListNode?, _ left: Int, _ right: Int) -> ListNode? {
    let dummy = ListNode(0)
    dummy.next = head

    var prev: ListNode? = dummy

    // 1. Move prev to node before `left`
    for _ in 1..<left {
        prev = prev?.next
    }

    // 2. Reverse sublist
    let start = prev?.next          // first node of sublist
    var curr = start?.next

    for _ in 0..<(right - left) {
        start?.next = curr?.next
        curr?.next = prev?.next
        prev?.next = curr
        curr = start?.next
    }

    return dummy.next
}

func levelOrder(_ root: BinaryTreeNode?) -> [[Int]] {
    guard let root = root else { return [] }

    var result = [[Int]]()
    var queue: [BinaryTreeNode] = [root]

    while !queue.isEmpty {
        let levelSize = queue.count
        var level = [Int]()

        for _ in 0..<levelSize {
            let node = queue.removeFirst()
            level.append(node.val)

            if let left = node.left {
                queue.append(left)
            }
            if let right = node.right {
                queue.append(right)
            }
        }

        result.append(level)
    }

    return result
}

func flatten(_ root: BinaryTreeNode?) {
    var prev: BinaryTreeNode? = nil

    func dfs(_ node: BinaryTreeNode?) {
        guard let node = node else { return }

        // Reverse preorder: right → left → root
        dfs(node.right)
        dfs(node.left)

        node.right = prev
        node.left = nil
        prev = node
    }

    dfs(root)
}

func sumNumbers(_ root: BinaryTreeNode?) -> Int {
    func dfs(_ node: BinaryTreeNode?, _ currentNumber: Int) -> Int {
        guard let node = node else { return 0 }

        let newNumber = currentNumber * 10 + node.val

        // If leaf, return number
        if node.left == nil && node.right == nil {
            return newNumber
        }

        // Otherwise, sum left and right
        return dfs(node.left, newNumber) + dfs(node.right, newNumber)
    }

    return dfs(root, 0)
}

func upsideDownBinaryTree(_ root: BinaryTreeNode?) -> BinaryTreeNode? {
    guard let root = root, let left = root.left else {
        return root
    }
    
    let newRoot = upsideDownBinaryTree(left)
    
    left.left = root.right
    left.right = root
    root.left = nil
    root.right = nil
    
    return newRoot
}

func isOneEditDistance(_ s: String, _ t: String) -> Bool {
    let sArr = Array(s)
    let tArr = Array(t)
    let m = sArr.count
    let n = tArr.count
    
    if abs(m - n) > 1 { return false }
    
    let (shorter, longer) = m <= n ? (sArr, tArr) : (tArr, sArr)
    let sLen = shorter.count
    let lLen = longer.count
    
    var i = 0, j = 0
    var foundDifference = false
    
    while i < sLen && j < lLen {
        if shorter[i] != longer[j] {
            if foundDifference { return false }
            foundDifference = true
            
            if sLen == lLen {
                i += 1  // replacement
            }
            // else: insertion/deletion → only move longer pointer
        } else {
            i += 1
        }
        j += 1
    }
    
    // Check if last char causes an extra edit
    return foundDifference || (lLen - sLen == 1)
}

func reverseWords(_ s: inout [Character]) {
    func reverse(_ arr: inout [Character], _ left: Int, _ right: Int) {
        var l = left, r = right
        while l < r {
            arr.swapAt(l, r)
            l += 1
            r -= 1
        }
    }

    let n = s.count
    reverse(&s, 0, n - 1)  // Step 1: reverse full array

    var start = 0
    for end in 0...n {
        if end == n || s[end] == " " {
            reverse(&s, start, end - 1) // Step 2: reverse each word
            start = end + 1
        }
    }
}

class WordDistance {
    var dict: [String: [Int]] = [:]

    init(_ words: [String]) {
        for (i, word) in words.enumerated() {
            dict[word, default: []].append(i)
        }
    }

    func shortest(_ word1: String, _ word2: String) -> Int {
        guard let list1 = dict[word1], let list2 = dict[word2] else { return Int.max }

        var i = 0, j = 0
        var minDist = Int.max

        while i < list1.count && j < list2.count {
            let diff = abs(list1[i] - list2[j])
            minDist = min(minDist, diff)
            if list1[i] < list2[j] {
                i += 1
            } else {
                j += 1
            }
        }

        return minDist
    }
}

// custom heap
func minMeetingRoomsCustomheap(_ intervals: [[Int]]) -> Int {
    guard !intervals.isEmpty else { return 0 }
    
    let sortedIntervals = intervals.sorted { $0[0] < $1[0] }
    var heap: [Int] = [] // min-heap for end times
    
    for interval in sortedIntervals {
        let start = interval[0]
        let end = interval[1]
        
        // Remove all meetings that have ended
        while !heap.isEmpty && heap[0] <= start {
            heap.removeFirst() // In real heap, pop min
        }
        
        heap.append(end)
        heap.sort() // maintain min-heap property
    }
    
    return heap.count
}

func generatePalindromes(_ s: String) -> [String] {
    let count = Dictionary(s.map { ($0, 1) }, uniquingKeysWith: +)
    
    // Check for odd counts
    var oddChar: Character? = nil
    var half = ""
    for (c, freq) in count {
        if freq % 2 != 0 {
            if oddChar != nil { return [] }
            oddChar = c
        }
        half += String(repeating: c, count: freq/2)
    }

    var res: [String] = []
    func permute(_ path: String, _ remaining: [Character]) {
        if remaining.isEmpty {
            let full = path + (oddChar != nil ? String(oddChar!) : "") + String(path.reversed())
            res.append(full)
            return
        }
        var used: Set<Character> = []
        for (i, c) in remaining.enumerated() {
            if used.contains(c) { continue }
            used.insert(c)
            var next = remaining
            next.remove(at: i)
            permute(path + String(c), next)
        }
    }

    permute("", Array(half))
    return res
}

/**
 Number of edges must be n-1

 Reason: Tree with n nodes has exactly n-1 edges

 If not, return false immediately

 Check connectivity:

 Use DFS/BFS/Union-Find to see if all nodes are connected

 Check cycles:

 DFS/BFS with parent tracking, or Union-Find

 So, conditions for valid tree:
 edges.count == n-1 AND graph is connected
 */

func validTree1(_ n: Int, _ edges: [[Int]]) -> Bool {
    if edges.count != n - 1 { return false }

    var graph = Array(repeating: [Int](), count: n)
    for e in edges {
        graph[e[0]].append(e[1])
        graph[e[1]].append(e[0])
    }

    var visited = Set<Int>()

    func dfs(_ node: Int) {
        visited.insert(node)
        for nei in graph[node] {
            if !visited.contains(nei) {
                dfs(nei)
            }
        }
    }

    dfs(0)
    return visited.count == n
}

func inorderSuccessor(_ root: BinaryTreeNode?, _ p: BinaryTreeNode?) -> BinaryTreeNode? {
    var succ: BinaryTreeNode? = nil
    var node = root
    
    while node != nil {
        if let val = p?.val {
            if val < node!.val {
                succ = node
                node = node!.left
            } else {
                node = node!.right
            }
        }
    }
    
    return succ
}

func inorderSuccessorRight(_ root: BinaryTreeNode?, _ p: BinaryTreeNode?) -> BinaryTreeNode? {
    if let right = p?.right {
        var node = right
        while node.left != nil {
            node = node.left!
        }
        return node
    }
    
    // If no right child, use iterative approach to find successor
    return inorderSuccessor(root, p)
}

func multiply(_ A: [[Int]], _ B: [[Int]]) -> [[Int]] {
    let m = A.count, k = A[0].count, n = B[0].count
    var C = Array(repeating: Array(repeating: 0, count: n), count: m)
    
    for i in 0..<m {
        for kk in 0..<k {
            if A[i][kk] != 0 {
                for j in 0..<n {
                    if B[kk][j] != 0 {
                        C[i][j] += A[i][kk] * B[kk][j]
                    }
                }
            }
        }
    }
    
    return C
}

func largestBSTSubtree(_ root: BinaryTreeNode?) -> Int {
    var maxSize = 0

    func dfs(_ node: BinaryTreeNode?) -> (minVal: Int, maxVal: Int, size: Int) {
        guard let node = node else {
            return (Int.max, Int.min, 0)
        }

        let left = dfs(node.left)
        let right = dfs(node.right)

        // If either subtree is invalid, or BST property breaks
        if left.size == -1 || right.size == -1 ||
           node.val <= left.maxVal || node.val >= right.minVal {
            return (0, 0, -1)
        }

        let size = left.size + right.size + 1
        maxSize = max(maxSize, size)

        let minVal = min(left.minVal, node.val)
        let maxVal = max(right.maxVal, node.val)

        return (minVal, maxVal, size)
    }

    dfs(root)
    return maxSize
}

// Given a sorted array nums and a quadratic function f(x) = ax^2 + bx + c

//Return a new array of f(nums[i]) in sorted order
//
//Must do it in O(n) time
func sortTransformedArray(_ nums: [Int], _ a: Int, _ b: Int, _ c: Int) -> [Int] {
    let n = nums.count
    var res = Array(repeating: 0, count: n)
    
    func f(_ x: Int) -> Int {
        return a*x*x + b*x + c
    }
    
    var i = 0, j = n - 1
    var idx = a >= 0 ? n - 1 : 0
    
    while i <= j {
        let left = f(nums[i])
        let right = f(nums[j])
        
        if a >= 0 {
            if left > right {
                res[idx] = left
                i += 1
            } else {
                res[idx] = right
                j -= 1
            }
            idx -= 1
        } else {
            if left < right {
                res[idx] = left
                i += 1
            } else {
                res[idx] = right
                j -= 1
            }
            idx += 1
        }
    }
    
    return res
}

func findLeaves(_ root: BinaryTreeNode?) -> [[Int]] {
    var result: [[Int]] = []

    func dfs(_ node: BinaryTreeNode?) -> Int {
        guard let node = node else { return -1 }

        let leftHeight = dfs(node.left)
        let rightHeight = dfs(node.right)
        let height = max(leftHeight, rightHeight) + 1

        if result.count == height {
            result.append([])
        }
        result[height].append(node.val)

        return height
    }

    dfs(root)
    return result
}

//1-2-3 -> 1-2-4; and 9-9-9 -> 1-0-0-0
func plusOne(_ head: ListNode?) -> ListNode? {
    let dummy = ListNode(0)
    dummy.next = head

    var lastNotNine: ListNode? = dummy
    var current = head

    while current != nil {
        if current!.val != 9 {
            lastNotNine = current
        }
        current = current!.next
    }

    lastNotNine!.val += 1

    current = lastNotNine!.next
    while current != nil {
        current!.val = 0
        current = current!.next
    }

    return dummy.val == 0 ? dummy.next : dummy
}

func treeToDoublyList(_ root: BinaryTreeNode?) -> BinaryTreeNode? {
    guard let root = root else { return nil }

    var head: BinaryTreeNode? = nil
    var tail: BinaryTreeNode? = nil

    func inorder(_ node: BinaryTreeNode?) {
        guard let node = node else { return }

        inorder(node.left)

        if tail == nil {
            head = node
        } else {
            tail!.right = node
            node.left = tail
        }
        tail = node

        inorder(node.right)
    }

    inorder(root)

    // Make it circular
    head!.left = tail
    tail!.right = head

    return head
}

// Given a binary tree, determine if you can remove exactly one edge so that the two resulting trees have equal sum
func checkEqualTree(_ root: BinaryTreeNode?) -> Bool {
    var seen = Set<Int>()
    
    func dfs(_ node: BinaryTreeNode?) -> Int {
        guard let node = node else { return 0 }
        let sum = node.val + dfs(node.left) + dfs(node.right)
        seen.insert(sum)
        return sum
    }
    
    let total = dfs(root)
    if total % 2 != 0 { return false }
    
    // Remove total sum to avoid using whole tree
    seen.remove(total)
    return seen.contains(total / 2)
}

func numIslands(_ grid: [[Character]]) -> Int {
    var grid = grid
    let rows = grid.count
    let cols = grid[0].count
    var count = 0

    func dfs(_ r: Int, _ c: Int) {
        guard r >= 0, r < rows, c >= 0, c < cols, grid[r][c] == "1" else { return }
        grid[r][c] = "0"  // mark visited
        dfs(r+1, c)
        dfs(r-1, c)
        dfs(r, c+1)
        dfs(r, c-1)
    }

    for r in 0..<rows {
        for c in 0..<cols {
            if grid[r][c] == "1" {
                count += 1
                dfs(r, c)
            }
        }
    }

    return count
}

func splitBST(_ root: BinaryTreeNode?, _ V: Int) -> [BinaryTreeNode?] {
    guard let root = root else {
        return [nil, nil]
    }

    if root.val <= V {
        let split = splitBST(root.right, V)
        root.right = split[0]     // ≤ V stays with root
        return [root, split[1]]   // root in left tree
    } else {
        let split = splitBST(root.left, V)
        root.left = split[1]      // > V stays with root
        return [split[0], root]   // root in right tree
    }
}

class RateLimiter {
    let maxRequests: Int
    let window: Int
    // Map each userId to a queue of timestamps
    var userRequests: [String: [Int]] = [:]
    
    init(maxRequests: Int, window: Int) {
        self.maxRequests = maxRequests
        self.window = window
    }
    
    func shouldAllowRequest(userId: String, timestamp: Int) -> Bool {
        if userRequests[userId] == nil {
            userRequests[userId] = []
        }
        
        var queue = userRequests[userId]!
        
        // Remove expired timestamps
        while let first = queue.first, first <= timestamp - window {
            queue.removeFirst()
        }
        
        if queue.count < maxRequests {
            queue.append(timestamp)
            userRequests[userId] = queue
            return true
        } else {
            userRequests[userId] = queue
            return false
        }
    }
}

func lengthOfLIS_DP(_ nums: [Int]) -> Int {
    guard !nums.isEmpty else { return 0 }

    let n = nums.count
    var dp = Array(repeating: 1, count: n)
    var result = 1

    for i in 1..<n {
        for j in 0..<i {
            if nums[j] < nums[i] {
                dp[i] = max(dp[i], dp[j] + 1)
            }
        }
        result = max(result, dp[i])
    }
    return result
}


func numSubarrayProductLessThanK(_ nums: [Int], _ k: Int) -> Int {
    var prod = 1, left = 0, count = 0
    for right in 0..<nums.count {
        prod *= nums[right]
        while prod >= k && left <= right {
            prod /= nums[left]
            left += 1
        }
        count += right - left + 1
    }
    return count

}

///
func rightSideView(_ root: TreeNode?) -> [Int] {
    var result = [Int]()
    func dfs(_ node: TreeNode?, _ level: Int) {
        guard let node = node else { return }
        if level == result.count {
            result.append(node.val)
        }
        dfs(node.right, level + 1)
        dfs(node.left, level + 1)
    }
    dfs(root, 0)
    return result
}

// 3[a2[c]] -> accaccacc
func decodeString(_ s: String) -> String {
    var stack: [(String, Int)] = []
    var currentNum = 0
    var currentStr = ""

    for char in s {
        if char.isNumber {
            currentNum = currentNum * 10 + char.wholeNumberValue!
        } else if char == "[" {
            stack.append((currentStr, currentNum))
            currentStr = ""
            currentNum = 0
        } else if char == "]" {
            let (prevStr, num) = stack.removeLast()
            currentStr = prevStr + String(repeating: currentStr, count: num)
        } else {
            currentStr.append(char)
        }
    }
    return currentStr
}

func threeSum(_ nums: [Int]) -> [[Int]] {
    let nums = nums.sorted()
    var res = [[Int]]()
    let n = nums.count
    
    for i in 0..<n-2 {
        if i > 0 && nums[i] == nums[i-1] { continue }
        var left = i + 1
        var right = n - 1
        while left < right {
            let sum = nums[i] + nums[left] + nums[right]
            if sum == 0 {
                res.append([nums[i], nums[left], nums[right]])
                left += 1
                right -= 1
                while left < right && nums[left] == nums[left - 1] { left += 1 }
                while left < right && nums[right] == nums[right + 1] { right -= 1 }
            } else if sum < 0 {
                left += 1
            } else {
                right -= 1
            }
        }
    }
    return res
}

func rotate(_ matrix: inout [[Int]]) {
    let n = matrix.count
    // Transpose
    for i in 0..<n {
        for j in i+1..<n {
            (matrix[i][j], matrix[j][i]) = (matrix[j][i], matrix[i][j])
        }
    }
    // Reverse each row
    for i in 0..<n {
        matrix[i].reverse()
    }
}


func trapRainWater(_ height: [Int]) -> Int {
    var left = 0, right = height.count - 1
    var leftMax = 0, rightMax = 0
    var res = 0

    while left < right {
        if height[left] < height[right] {
            leftMax = max(leftMax, height[left])
            res += leftMax - height[left]
            left += 1
        } else {
            rightMax = max(rightMax, height[right])
            res += rightMax - height[right]
            right -= 1
        }
    }
    return res
}

//local is one path, n global is any paths
func diameterOfBinaryTree(_ root: TreeNode?) -> Int {
    var diameter = 0

    func dfs(_ node: TreeNode?) -> Int {
        guard let node = node else { return 0 }
        let left = dfs(node.left)
        let right = dfs(node.right)
        diameter = max(diameter, left + right)
        return 1 + max(left, right)
    }

    dfs(root)
    return diameter
}

func wordladderLength(_ beginWord: String, _ endWord: String, _ wordList: [String]) -> Int {
    var wordSet = Set(wordList)
    if !wordSet.contains(endWord) { return 0 }

    var patternMap = [String: [String]]()
    let wordLen = beginWord.count

    // Build pattern map
    for word in wordSet {
        let chars = Array(word)
        for i in 0..<wordLen {
            var pattern = chars
            pattern[i] = "*"
            let key = String(pattern)
            patternMap[key, default: []].append(word)
        }
    }

    var queue = [(beginWord, 1)]
    var visited = Set([beginWord])
    var index = 0

    while index < queue.count {
        let (word, level) = queue[index]
        index += 1

        let chars = Array(word)
        for i in 0..<wordLen {
            var pattern = chars
            pattern[i] = "*"
            let key = String(pattern)

            for next in patternMap[key, default: []] {
                if next == endWord { return level + 1 }
                if !visited.contains(next) {
                    visited.insert(next)
                    queue.append((next, level + 1))
                }
            }
        }
    }
    return 0
}

func kClosest(_ points: [[Int]], _ k: Int) -> [[Int]] {
    return points.sorted {
        $0[0]*$0[0] + $0[1]*$0[1] <
        $1[0]*$1[0] + $1[1]*$1[1]
    }.prefix(k).map { $0 }
}

func findAnagrams(_ s: String, _ p: String) -> [Int] {
    let sArr = Array(s), pArr = Array(p)
    if sArr.count < pArr.count { return [] }

    var freq = [Character: Int]()
    for c in pArr { freq[c, default: 0] += 1 }

    var left = 0, right = 0, matches = 0
    var res = [Int]()

    while right < sArr.count {
        let c = sArr[right]
        if let v = freq[c] {
            freq[c] = v - 1
            if v - 1 == 0 { matches += 1 }
        }
        right += 1

        if right - left == pArr.count {
            if matches == freq.count { res.append(left) }
            let lc = sArr[left]
            if let v = freq[lc] {
                if v == 0 { matches -= 1 }
                freq[lc] = v + 1
            }
            left += 1
        }
    }
    return res
}

//eg 719+-3-42+
func evalRPN(_ tokens: [String]) -> Int {
    var stack = [Int]()
    for t in tokens {
        if let num = Int(t) {
            stack.append(num)
        } else {
            let b = stack.removeLast()
            let a = stack.removeLast()
            switch t {
            case "+": stack.append(a + b)
            case "-": stack.append(a - b)
            case "*": stack.append(a * b)
            case "/": stack.append(a / b)
            default: break
            }
        }
    }
    return stack.last!
}

func generateParenthesis(_ n: Int) -> [String] {
    var res = [String]()

    func dfs(_ cur: String, _ open: Int, _ close: Int) {
        if cur.count == 2 * n {
            res.append(cur)
            return
        }
        if open < n {
            dfs(cur + "(", open + 1, close)
        }
        if close < open {
            dfs(cur + ")", open, close + 1)
        }
    }

    dfs("", 0, 0)
    return res
}

func longestIncreasingPath(_ matrix: [[Int]]) -> Int {
    guard !matrix.isEmpty else { return 0 }
    let m = matrix.count, n = matrix[0].count
    var dp = Array(repeating: Array(repeating: 0, count: n), count: m)
    let dirs = [(1,0),(-1,0),(0,1),(0,-1)]

    func dfs(_ r: Int, _ c: Int) -> Int {
        if dp[r][c] > 0 { return dp[r][c] }
        var maxLen = 1
        for (dr, dc) in dirs {
            let nr = r + dr, nc = c + dc
            if nr >= 0, nr < m, nc >= 0, nc < n,
               matrix[nr][nc] > matrix[r][c] {
                maxLen = max(maxLen, 1 + dfs(nr, nc))
            }
        }
        dp[r][c] = maxLen
        return maxLen
    }

    var res = 0
    for i in 0..<m {
        for j in 0..<n {
            res = max(res, dfs(i,j))
        }
    }
    return res
}


//1
/// \
//2   3
// / \
//4   5

// serialize/desirolaze tree to/from string-
// leafs added as null- "1,2,null,null,3,4,null,null,5,null,null"

class Codec {

    func serialize(_ root: TreeNode?) -> String {
        var res = [String]()
        // preorder
        func dfs(_ node: TreeNode?) {
            guard let node = node else {
                res.append("null")
                return
            }
            res.append(String(node.val))
            dfs(node.left)
            dfs(node.right)
        }
        
        dfs(root)
        return res.joined(separator: ",")
    }

    func deserialize(_ data: String) -> TreeNode? {
        var values = data.split(separator: ",").map(String.init)
        var index = 0
        
        func dfs() -> TreeNode? {
            if values[index] == "null" {
                index += 1
                return nil
            }
            let node = TreeNode(Int(values[index])!)
            index += 1
            node.left = dfs()
            node.right = dfs()
            return node
        }
        
        return dfs()
    }
}

// hierholzer's algo
func findItinerary(_ tickets: [[String]]) -> [String] {
    var graph = [String: [String]]()
    for ticket in tickets { graph[ticket[0], default: []].append(ticket[1]) }
    for key in graph.keys { graph[key]!.sort(by: >) } // reverse for stack pop

    var res = [String]()
    func visit(_ node: String) {
        var stack = graph[node] ?? []
        while !stack.isEmpty {
            let next = stack.removeLast()
            graph[node] = stack
            visit(next)
            stack = graph[node] ?? []
        }
        res.append(node)
    }

    visit("JFK")
    return res.reversed()
}


func insertInterval(_ intervals: [[Int]], _ newInterval: [Int]) -> [[Int]] {
    var res = [[Int]]()
    var newInt = newInterval

    for i in intervals {
        if i[1] < newInt[0] {
            res.append(i)
        } else if i[0] > newInt[1] {
            res.append(newInt)
            newInt = i
        } else {
            newInt[0] = min(newInt[0], i[0])
            newInt[1] = max(newInt[1], i[1])
        }
    }
    res.append(newInt)
    return res
}

// set
func longestConsecutiveSequencelength(_ nums: [Int]) -> Int {
    let setNums = Set(nums)
    var longest = 0

    for num in setNums where !setNums.contains(num - 1) {
        var curr = num
        var length = 1
        while setNums.contains(curr + 1) {
            curr += 1
            length += 1
        }
        longest = max(longest, length)
    }
    return longest
}

let r = "aronn".sorted(by: >)
func groupAnagrams(_ strs: [String]) -> [[String]] {
    var map = [String: [String]]()

    for s in strs {
        var count = Array(repeating: 0, count: 26)
        for c in s {
            count[Int(c.asciiValue! - 97)] += 1
        }
        let key = count.map(String.init).joined(separator: "#")
        map[key, default: []].append(s)
    }
    return Array(map.values)
}

func spiralOrder(_ matrix: [[Int]]) -> [Int] {
    var res = [Int]()
    var top = 0, bottom = matrix.count - 1
    var left = 0, right = matrix[0].count - 1

    while top <= bottom && left <= right {
        for j in left...right { res.append(matrix[top][j]) }
        top += 1
        for i in top...bottom { res.append(matrix[i][right]) }
        right -= 1
        if top <= bottom {
            for j in stride(from: right, through: left, by: -1) {
                res.append(matrix[bottom][j])
            }
            bottom -= 1
        }
        if left <= right {
            for i in stride(from: bottom, through: top, by: -1) {
                res.append(matrix[i][left])
            }
            left += 1
        }
    }
    return res
}











// ### Pragma  med to hard
func sequenceReconstruction(_ org: [Int], _ seqs: [[Int]]) -> Bool {
    var graph: [Int: Set<Int>] = [:]
    var indegree: [Int: Int] = [:]

    // Initialize nodes
    for seq in seqs {
        for num in seq {
            graph[num, default: []] = []
            indegree[num, default: 0] += 0
        }
    }

    // Build graph
    for seq in seqs {
        for i in 1..<seq.count {
            let u = seq[i - 1], v = seq[i]
            if !graph[u]!.contains(v) {
                graph[u]!.insert(v)
                indegree[v, default: 0] += 1
            }
        }
    }

    // All elements in org must appear
    if indegree.count != org.count { return false }

    // Queue of zero-indegree nodes
    var queue = indegree.filter { $0.value == 0 }.map { $0.key }
    var idx = 0

    while !queue.isEmpty {
        // Must be unique
        if queue.count != 1 { return false }

        let curr = queue.removeFirst()
        if curr != org[idx] { return false }
        idx += 1

        for next in graph[curr]! {
            indegree[next]! -= 1
            if indegree[next] == 0 {
                queue.append(next)
            }
        }
    }

    return idx == org.count
}
func pathSumIV(_ nums: [Int]) -> Int {
    var map = [Int: Int]()
    
    for num in nums {
        let d = num / 100
        let p = (num / 10) % 10
        let v = num % 10
        map[d * 10 + p] = v
    }
    
    var result = 0
    
    func dfs(_ d: Int, _ p: Int, _ sum: Int) {
        let key = d * 10 + p
        guard let val = map[key] else { return }
        
        let currSum = sum + val
        let leftKey = (d + 1) * 10 + (2 * p - 1)
        let rightKey = (d + 1) * 10 + (2 * p)
        
        if map[leftKey] == nil && map[rightKey] == nil {
            result += currSum
            return
        }
        
        dfs(d + 1, 2 * p - 1, currSum)
        dfs(d + 1, 2 * p, currSum)
    }
    
    dfs(1, 1, 0)
    return result
}

func findClosestLeaf(_ root: BinaryTreeNode?, _ k: Int) -> Int {
    guard let root = root else { return -1 }
    
    var graph = [BinaryTreeNode: [BinaryTreeNode]]()
    var target: BinaryTreeNode?

    func build(_ node: BinaryTreeNode?, _ parent: BinaryTreeNode?) {
        guard let node = node else { return }
        if node.val == k { target = node }
        if graph[node] == nil { graph[node] = [] }
        if let p = parent {
            graph[node]!.append(p)
            graph[p, default: []].append(node)
        }
        build(node.left, node)
        build(node.right, node)
    }

    build(root, nil)
    guard let start = target else { return -1 }

    var visited = Set<BinaryTreeNode>()
    var queue = [start]

    while !queue.isEmpty {
        var nextQueue: [BinaryTreeNode] = []
        for node in queue {
            visited.insert(node)
            if node.left == nil && node.right == nil { return node.val }
            for nei in graph[node]! where !visited.contains(nei) {
                nextQueue.append(nei)
            }
        }
        queue = nextQueue
    }

    return -1
}

func pourWater(_ heights: [Int], _ V: Int, _ K: Int) -> [Int] {
    var heights = heights
    let n = heights.count

    for _ in 0..<V {
        var i = K
        // Go left
        while i > 0 && heights[i] >= heights[i-1] {
            i -= 1
        }
        while i < K && heights[i] == heights[i+1] {
            i += 1
        }
        if i != K {
            heights[i] += 1
            continue
        }

        // Go right
        i = K
        while i < n-1 && heights[i] >= heights[i+1] {
            i += 1
        }
        while i > K && heights[i] == heights[i-1] {
            i -= 1
        }
        heights[i] += 1
    }

    return heights
}
/***
 pattern = "abab", s = "redblueredblue" → true
 pattern = "aaaa", s = "asdasdasdasd" → true
 pattern = "aabb", s = "xyzabcxzyabc" → false
*/
func wordPatternMatch(_ pattern: String, _ s: String) -> Bool {
    var map: [Character: String] = [:]
    var used: Set<String> = []
    let pArr = Array(pattern)
    let sArr = Array(s)
    
    func backtrack(_ pi: Int, _ si: Int) -> Bool {
        if pi == pArr.count && si == sArr.count { return true }
        if pi == pArr.count || si == sArr.count { return false }
        
        let c = pArr[pi]
        
        if let mapped = map[c] {
            // mapped exists → check match
            let end = si + mapped.count
            if end > sArr.count { return false }
            if String(sArr[si..<end]) != mapped { return false }
            return backtrack(pi + 1, end)
        } else {
            // try all possible substrings
            for end in (si + 1)...sArr.count {
                let sub = String(sArr[si..<end])
                if used.contains(sub) { continue }
                
                map[c] = sub
                used.insert(sub)
                
                if backtrack(pi + 1, end) { return true }
                
                map[c] = nil
                used.remove(sub)
            }
            return false
        }
    }
    
    return backtrack(0, 0)
}

//Use a Max Heap
//
//Track cooldown using a queue
func leastInterval(_ tasks: [Character], _ n: Int) -> Int {
    var freq = [Character: Int]()
    for t in tasks {
        freq[t, default: 0] += 1
    }

    var heap = Heap<Int>(sort: >)
    for count in freq.values {
        heap.push(count)
    }

    var time = 0
    var cooldown = [(Int, Int)]() // (count, readyTime)

    while !heap.arr.isEmpty || !cooldown.isEmpty {
        time += 1

        if let count = heap.pop() {
            if count - 1 > 0 {
                cooldown.append((count - 1, time + n))
            }
        }

        if let first = cooldown.first, first.1 == time {
            heap.push(first.0)
            cooldown.removeFirst()
        }
    }
    return time
}


func setZeroes(_ matrix: inout [[Int]]) {
    let m = matrix.count, n = matrix[0].count
    var firstRow = false, firstCol = false

    for i in 0..<m { if matrix[i][0] == 0 { firstCol = true } }
    for j in 0..<n { if matrix[0][j] == 0 { firstRow = true } }

    for i in 1..<m {
        for j in 1..<n where matrix[i][j] == 0 {
            matrix[i][0] = 0
            matrix[0][j] = 0
        }
    }

    for i in 1..<m {
        for j in 1..<n {
            if matrix[i][0] == 0 || matrix[0][j] == 0 {
                matrix[i][j] = 0
            }
        }
    }

    if firstRow { for j in 0..<n { matrix[0][j] = 0 } }
    if firstCol { for i in 0..<m { matrix[i][0] = 0 } }
}

// multi source BFS
func orangesRotting(_ grid: [[Int]]) -> Int {
    var g = grid
    let m = g.count, n = g[0].count
    var queue = [(Int, Int)]()
    var fresh = 0, minutes = 0

    for i in 0..<m {
        for j in 0..<n {
            if g[i][j] == 2 { queue.append((i, j)) }
            if g[i][j] == 1 { fresh += 1 }
        }
    }

    let dirs = [(1,0),(-1,0),(0,1),(0,-1)]
    while !queue.isEmpty && fresh > 0 {
        minutes += 1
        for _ in 0..<queue.count {
            let (x,y) = queue.removeFirst()
            for d in dirs {
                let nx = x + d.0, ny = y + d.1
                if nx>=0 && ny>=0 && nx<m && ny<n && g[nx][ny] == 1 {
                    g[nx][ny] = 2
                    fresh -= 1
                    queue.append((nx, ny))
                }
            }
        }
    }
    return fresh == 0 ? minutes : -1
}

func lengthOfLIS(_ nums: [Int]) -> Int {
    var arr = [Int]()
    for n in nums {
        if let i = arr.firstIndex(where: { $0 >= n }) {
            arr[i] = n
        } else {
            arr.append(n)
        }
    }
    return arr.count
}


func rob(_ nums: [Int]) -> Int {
    var prev = 0, curr = 0
    for n in nums {
        let temp = max(curr, prev + n)
        prev = curr
        curr = temp
    }
    return curr
}


func canJump(_ nums: [Int]) -> Bool {
    var reach = 0
    for i in 0..<nums.count {
        if i > reach { return false }
        reach = max(reach, i + nums[i])
    }
    return true
}


func maxProduct(_ nums: [Int]) -> Int {
    var maxP = nums[0], minP = nums[0], res = nums[0]

    for i in 1..<nums.count {
        let n = nums[i]
        let temp = max(n, maxP * n, minP * n)
        minP = min(n, maxP * n, minP * n)
        maxP = temp
        res = max(res, maxP)
    }
    return res
}


func letterCombinations(_ digits: String) -> [String] {
    if digits.isEmpty { return [] }
    let map = [
        "2":"abc","3":"def","4":"ghi","5":"jkl",
        "6":"mno","7":"pqrs","8":"tuv","9":"wxyz"
    ]
    let digits = Array(digits)
    var res = [String]()

    func dfs(_ i: Int, _ cur: String) {
        if i == digits.count {
            res.append(cur)
            return
        }
        for c in map[String(digits[i])]! {
            dfs(i + 1, cur + String(c))
        }
    }

    dfs(0, "")
    return res
}


func canPartition(_ nums: [Int]) -> Bool {
    let sum = nums.reduce(0, +)
    if sum % 2 != 0 { return false }
    let target = sum / 2
    var dp = Array(repeating: false, count: target + 1)
    dp[0] = true

    for n in nums {
        for i in stride(from: target, through: n, by: -1) {
            dp[i] = dp[i] || dp[i - n]
        }
    }
    return dp[target]
}


func buildTree(_ preorder: [Int], _ inorder: [Int]) -> TreeNode? {
    var idx = 0
    let map = Dictionary(uniqueKeysWithValues: inorder.enumerated().map { ($1, $0) })

    func dfs(_ l: Int, _ r: Int) -> TreeNode? {
        if l > r { return nil }
        let val = preorder[idx]
        idx += 1
        let root = TreeNode(val)
        let mid = map[val]!
        root.left = dfs(l, mid - 1)
        root.right = dfs(mid + 1, r)
        return root
    }
    return dfs(0, inorder.count - 1)
}


func kthSmallest(_ root: TreeNode?, _ k: Int) -> Int {
    var k = k
    var res = 0

    func dfs(_ node: TreeNode?) {
        guard let node = node else { return }
        dfs(node.left)
        k -= 1
        if k == 0 { res = node.val }
        dfs(node.right)
    }
    dfs(root)
    return res
}

func wordBreak(_ s: String, _ wordDict: [String]) -> Bool {
    let s = Array(s)
    let set = Set(wordDict)
    var dp = Array(repeating: false, count: s.count + 1)
    dp[0] = true

    for i in 1...s.count {
        for j in 0..<i where dp[j] {
            if set.contains(String(s[j..<i])) {
                dp[i] = true
                break
            }
        }
    }
    return dp[s.count]
}
