import Foundation

/// Fast, pure-Swift weighted A* Ball Sort solver for live on-device Hints,
/// Deadlock verification, and guaranteed-solvable Daily Sort puzzles.
enum BallSortSolver {

    struct CompactState: Hashable {
        let canonical: [TubeKey]
    }

    struct TubeKey: Hashable, Comparable {
        let capacity: Int
        let colors: [Int]

        static func < (lhs: TubeKey, rhs: TubeKey) -> Bool {
            if lhs.capacity != rhs.capacity { return lhs.capacity < rhs.capacity }
            return lhs.colors.lexicographicallyPrecedes(rhs.colors)
        }
    }

    private struct SearchNode {
        let fScore: Double
        let gScore: Int
        let tubes: [[Int]]
        let firstMove: (Int, Int)?
        let lastMove: (Int, Int)?
    }

    /// Simple binary min-heap keyed on fScore for O(log N) A* pops.
    private struct MinHeap {
        private var items: [SearchNode] = []
        var isEmpty: Bool { items.isEmpty }

        mutating func push(_ node: SearchNode) {
            items.append(node)
            siftUp(items.count - 1)
        }

        mutating func pop() -> SearchNode? {
            guard !items.isEmpty else { return nil }
            if items.count == 1 { return items.removeLast() }
            let top = items[0]
            items[0] = items.removeLast()
            siftDown(0)
            return top
        }

        private mutating func siftUp(_ idx: Int) {
            var child = idx
            while child > 0 {
                let parent = (child - 1) / 2
                if items[child].fScore < items[parent].fScore {
                    items.swapAt(child, parent)
                    child = parent
                } else {
                    break
                }
            }
        }

        private mutating func siftDown(_ idx: Int) {
            var parent = idx
            let count = items.count
            while true {
                let left = parent * 2 + 1
                let right = left + 1
                var smallest = parent
                if left < count && items[left].fScore < items[smallest].fScore {
                    smallest = left
                }
                if right < count && items[right].fScore < items[smallest].fScore {
                    smallest = right
                }
                if smallest == parent { break }
                items.swapAt(parent, smallest)
                parent = smallest
            }
        }
    }

    // MARK: - Legal Move & Deadlock Checks

    static func canPour(from src: TubeState, to dst: TubeState, targetSize: Int) -> Bool {
        guard !src.isEmpty, !dst.isFull else { return false }
        if src.isComplete(targetSize: targetSize) { return false }
        guard let srcColor = src.topColor else { return false }
        if dst.isEmpty { return true }
        return dst.topColor == srcColor
    }

    /// Returns true if at least one meaningful (non-deadlocked) move exists.
    static func hasUsefulLegalMove(tubes: [TubeState], targetSize: Int) -> Bool {
        for i in tubes.indices {
            let src = tubes[i]
            if src.isEmpty || src.isComplete(targetSize: targetSize) { continue }
            let srcMono = src.isMonochrome && src.orbs.allSatisfy { $0.isRevealed }
            for j in tubes.indices where i != j {
                let dst = tubes[j]
                guard canPour(from: src, to: dst, targetSize: targetSize) else { continue }
                // Pouring a monochrome stack into an empty tube of equal/smaller capacity makes no progress
                if dst.isEmpty && srcMono && dst.capacity <= src.capacity {
                    continue
                }
                return true
            }
        }
        return false
    }

    // MARK: - Weighted A* Solver

    /// Computes a winning next move `(fromTubeIndex, toTubeIndex)` from the current board.
    /// Uses full board color knowledge (safe for Hint) and falls back to best heuristic progress move.
    static func findNextMove(
        tubes: [[Int]],
        capacities: [Int],
        colorSize: Int,
        maxExpansions: Int = 28_000,
        weight: Double = 1.9
    ) -> (from: Int, to: Int)? {
        if isSolved(tubes, colorSize: colorSize) { return nil }

        var heap = MinHeap()
        var visited: [CompactState: Int] = [:]
        visited.reserveCapacity(min(maxExpansions, 16_384))

        let startKey = canonicalKey(tubes: tubes, capacities: capacities)
        visited[startKey] = 0
        let h0 = heuristic(tubes: tubes)
        heap.push(SearchNode(fScore: weight * Double(h0), gScore: 0, tubes: tubes, firstMove: nil, lastMove: nil))

        var expansions = 0
        var bestFallbackMove: (Int, Int)? = nil
        var bestFallbackH = Int.max

        while let node = heap.pop(), expansions < maxExpansions {
            expansions += 1
            let state = node.tubes
            let n = state.count
            var usedEmptyCaps = Set<Int>()

            for i in 0..<n {
                let src = state[i]
                if src.isEmpty { continue }
                if isCompleteTube(src, colorSize: colorSize) { continue }

                let srcColor = src[src.count - 1]
                let srcMono = isMonochromeTube(src)
                let run = topRunLength(src)

                for j in 0..<n where i != j {
                    let dst = state[j]
                    let space = capacities[j] - dst.count
                    if space <= 0 { continue }

                    if dst.isEmpty {
                        if srcMono && capacities[j] <= capacities[i] { continue }
                        if usedEmptyCaps.contains(capacities[j]) { continue }
                        usedEmptyCaps.insert(capacities[j])
                    } else if dst[dst.count - 1] != srcColor {
                        continue
                    }

                    let moveCount = min(run, space)
                    if dst.isEmpty && srcMono && moveCount < src.count { continue }
                    if let last = node.lastMove, last.0 == j && last.1 == i { continue }

                    var next = state
                    next[i].removeLast(moveCount)
                    next[j].append(contentsOf: repeatElement(srcColor, count: moveCount))

                    let first = node.firstMove ?? (i, j)
                    if isSolved(next, colorSize: colorSize) {
                        return (first.0, first.1)
                    }

                    let ng = node.gScore + 1
                    let key = canonicalKey(tubes: next, capacities: capacities)
                    if let prevG = visited[key], prevG <= ng { continue }
                    visited[key] = ng

                    let nh = heuristic(tubes: next)
                    if nh < bestFallbackH {
                        bestFallbackH = nh
                        bestFallbackMove = first
                    }
                    let nf = Double(ng) + weight * Double(nh)
                    heap.push(SearchNode(fScore: nf, gScore: ng, tubes: next, firstMove: first, lastMove: (i, j)))
                }
            }
        }

        if let fb = bestFallbackMove {
            return (fb.0, fb.1)
        }
        return nil
    }

    /// Returns solver solution move count if solvable within `maxExpansions`, or `nil`.
    static func solveMoveCount(
        tubes: [[Int]],
        capacities: [Int],
        colorSize: Int,
        maxExpansions: Int = 20_000,
        weight: Double = 1.9
    ) -> Int? {
        if isSolved(tubes, colorSize: colorSize) { return 0 }

        var heap = MinHeap()
        var visited: [CompactState: Int] = [:]
        visited[canonicalKey(tubes: tubes, capacities: capacities)] = 0
        heap.push(SearchNode(fScore: weight * Double(heuristic(tubes: tubes)), gScore: 0, tubes: tubes, firstMove: nil, lastMove: nil))

        var expansions = 0
        while let node = heap.pop(), expansions < maxExpansions {
            expansions += 1
            let state = node.tubes
            let n = state.count
            var usedEmptyCaps = Set<Int>()

            for i in 0..<n {
                let src = state[i]
                if src.isEmpty || isCompleteTube(src, colorSize: colorSize) { continue }
                let srcColor = src[src.count - 1]
                let srcMono = isMonochromeTube(src)
                let run = topRunLength(src)

                for j in 0..<n where i != j {
                    let dst = state[j]
                    let space = capacities[j] - dst.count
                    if space <= 0 { continue }

                    if dst.isEmpty {
                        if srcMono && capacities[j] <= capacities[i] { continue }
                        if usedEmptyCaps.contains(capacities[j]) { continue }
                        usedEmptyCaps.insert(capacities[j])
                    } else if dst[dst.count - 1] != srcColor {
                        continue
                    }

                    let moveCount = min(run, space)
                    if dst.isEmpty && srcMono && moveCount < src.count { continue }
                    if let last = node.lastMove, last.0 == j && last.1 == i { continue }

                    var next = state
                    next[i].removeLast(moveCount)
                    next[j].append(contentsOf: repeatElement(srcColor, count: moveCount))

                    let ng = node.gScore + 1
                    if isSolved(next, colorSize: colorSize) {
                        return ng
                    }

                    let key = canonicalKey(tubes: next, capacities: capacities)
                    if let prevG = visited[key], prevG <= ng { continue }
                    visited[key] = ng

                    let nh = heuristic(tubes: next)
                    heap.push(SearchNode(fScore: Double(ng) + weight * Double(nh), gScore: ng, tubes: next, firstMove: nil, lastMove: (i, j)))
                }
            }
        }
        return nil
    }

    // MARK: - Internal Helpers

    private static func isMonochromeTube(_ tube: [Int]) -> Bool {
        guard let first = tube.first else { return false }
        for c in tube where c != first { return false }
        return true
    }

    private static func isCompleteTube(_ tube: [Int], colorSize: Int) -> Bool {
        tube.count == colorSize && isMonochromeTube(tube)
    }

    private static func isSolved(_ tubes: [[Int]], colorSize: Int) -> Bool {
        for t in tubes where !t.isEmpty {
            if !isCompleteTube(t, colorSize: colorSize) { return false }
        }
        return true
    }

    private static func topRunLength(_ tube: [Int]) -> Int {
        guard let top = tube.last else { return 0 }
        var count = 0
        for c in tube.reversed() {
            if c == top { count += 1 } else { break }
        }
        return count
    }

    private static func canonicalKey(tubes: [[Int]], capacities: [Int]) -> CompactState {
        var keys: [TubeKey] = []
        keys.reserveCapacity(tubes.count)
        for i in 0..<tubes.count {
            keys.append(TubeKey(capacity: capacities[i], colors: tubes[i]))
        }
        keys.sort()
        return CompactState(canonical: keys)
    }

    private static func heuristic(tubes: [[Int]]) -> Int {
        var transitions = 0
        var bottomCounts: [Int: Int] = [:]
        for t in tubes where !t.isEmpty {
            let first = t[0]
            bottomCounts[first, default: 0] += 1
            var prev = first
            if t.count > 1 {
                for idx in 1..<t.count {
                    let cur = t[idx]
                    if cur != prev {
                        transitions += 1
                        prev = cur
                    }
                }
            }
        }
        var splitBottoms = 0
        for count in bottomCounts.values where count > 1 {
            splitBottoms += (count - 1)
        }
        return transitions + splitBottoms
    }
}
