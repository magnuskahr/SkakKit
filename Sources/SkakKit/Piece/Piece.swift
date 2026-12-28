import Foundation

public struct Piece {

    private let mechanics: PieceMechanics

    public let color: Color
    public let identifier: PieceIdentifier

    public init(color: Color, identifier: PieceIdentifier) {
        self.color = color
        self.identifier = identifier
        switch identifier {
        case .pawn: self.mechanics = PawnMechanics()
        case .rook: self.mechanics = CrossMechanics()
        case .bishop: self.mechanics = DiagonalMechanics()
        case .knight: self.mechanics = KnightMechanics()
        case .king: self.mechanics = KingMechanics()
        case .queen: self.mechanics = QueenMechanics()
        }
    }

    /// Squares this piece attacks from `origins`, given all occupied squares.
    /// `occupiers` may include the attacking pieces themselves; they are ignored as blockers.
    public func reachingSquares(from origins: Bitboard, occupiers: Bitboard) -> Bitboard {
        mechanics.reachingSquares(from: origins, occupiers: occupiers, color: color)
    }

    /// Pseudo-legal destinations from `origins`. This still includes squares
    /// occupied by friendly pieces; the caller is responsible for filtering those out.
    public func moves(from origins: Bitboard, occupiers: Bitboard) -> Bitboard {
        mechanics.moves(from: origins, occupiers: occupiers, color: color)
    }

    public static let whitePawn = Piece(color: .white, identifier: .pawn)
    public static let blackPawn = Piece(color: .black, identifier: .pawn)

    public static let whiteRook = Piece(color: .white, identifier: .rook)
    public static let blackRook = Piece(color: .black, identifier: .rook)

    public static let whiteBishop = Piece(color: .white, identifier: .bishop)
    public static let blackBishop = Piece(color: .black, identifier: .bishop)

    public static let whiteKnight = Piece(color: .white, identifier: .knight)
    public static let blackKnight = Piece(color: .black, identifier: .knight)

    public static let whiteQueen = Piece(color: .white, identifier: .queen)
    public static let blackQueen = Piece(color: .black, identifier: .queen)

    public static let whiteKing = Piece(color: .white, identifier: .king)
    public static let blackKing = Piece(color: .black, identifier: .king)
}

extension Piece: Equatable {
    public static func == (lhs: Piece, rhs: Piece) -> Bool {
        lhs.color == rhs.color && lhs.identifier == rhs.identifier
    }
}

extension Piece: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(color)
        hasher.combine(identifier)
    }
}

extension Piece: Promoteable {
    public var promotions: [PieceIdentifier] {
        identifier == .pawn ? [.rook, .bishop, .knight, .queen] : []
    }
}

extension Piece {
    public var representation: String {
        switch color {
        case .black: return identifier.representation.lowercased()
        case .white: return identifier.representation.uppercased()
        }
    }
}

extension Piece: CustomStringConvertible {
    public var description: String {
        "\(color) \(identifier)"
    }
}
