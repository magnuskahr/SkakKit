import Foundation

public struct Position {
    public let file: File
    public let rank: Rank

    public init(file: File, rank: Rank) {
        self.file = file
        self.rank = rank
    }
}

extension Position: Equatable { }
extension Position: Hashable { }
