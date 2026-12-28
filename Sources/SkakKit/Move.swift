import Foundation

public struct Move {

    public let from: Position
    public let to: Position

    public init(from: Position, to: Position) {
        self.from = from
        self.to = to
    }

    public var isDiagonal: Bool {
        abs(from.file.rawValue - to.file.rawValue) == abs(from.rank.rawValue - to.rank.rawValue)
    }

    public var isHorizontal: Bool {
        from.rank == to.rank
    }

    public var isVertical: Bool {
        from.file == to.file
    }
}
