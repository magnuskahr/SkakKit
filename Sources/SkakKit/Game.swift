import Foundation

/// Game contains all logic
public struct Game {

    public private(set) var playerInTurn: Color = .white
    public private(set) var board: Board

    public init(board: Board = Board()) {
        self.board = board
    }

    @discardableResult
    public mutating func perform(move: Move, promoter: Promoter? = nil) -> Result<Void, MoveError> {

        guard let piece = board.piece(at: move.from) else {
            return .failure(.empty)
        }

        guard piece.color == playerInTurn else {
            return .failure(.wrongColor)
        }

        guard move.from != move.to else {
            return .failure(.illegal)
        }

        guard attackability(of: move.to) else {
            return .failure(.illegal)
        }

        guard moveIsWithinPieceMechanics(piece: piece, position: move.from, endpoint: move.to) else {
            return .failure(.illegal)
        }

        var promotedPiece: Piece?
        if shouldPromote(candidate: piece, on: move.to) {
            guard let promoter else {
                return .failure(.promotionRequired)
            }
            let choices = piece.promotions.map { Piece(color: piece.color, identifier: $0) }
            let chosen = promoter.choose(between: choices)
            guard choices.contains(chosen) else {
                return .failure(.illegal)
            }
            promotedPiece = chosen
        }

        guard board.perform(move: move) else {
            return .failure(.illegal)
        }

        if let promotedPiece {
            board.clear(at: move.to)
            board.place(piece: promotedPiece, at: move.to)
        }

        playerInTurn = playerInTurn == .white ? .black : .white

        return .success(())
    }

    /// Decides whether a piece is able to be promoted or not.
    /// A white pawn is promoted at rank 8, and a black pawn is promoted at rank 1.
    /// - Parameter candidate: the candidate to promote
    /// - Parameter destination: the destination to promote on
    public func shouldPromote(candidate: Piece, on destination: Position) -> Bool {
        guard candidate.identifier == .pawn else {
            return false
        }

        switch candidate.color {
        case .black: return destination.rank == .one
        case .white: return destination.rank == .eight
        }
    }

    /// Check the attackability of a position.
    /// A position is attackable, if its either free or occupied by the other player
    /// - Parameter position: position to check attackability for
    public func attackability(of position: Position) -> Bool {
        guard let piece = board.piece(at: position) else {
            // If the position is free
            return true
        }

        return piece.color != playerInTurn
    }

    public func moveIsWithinPieceMechanics(piece: Piece, position: Position, endpoint: Position) -> Bool {
        guard let attackerBoard = board.bitboards[piece], attackerBoard.occupied(at: position) else {
            return false
        }

        let origin = Bitboard(marked: position)
        let occupiers = board.occupiedSquares ^ origin
        let destinations = piece.moves(from: origin, occupiers: occupiers)

        return destinations.occupied(at: endpoint)
    }
}

extension Game {
    public enum MoveError: Error, Equatable {
        case empty
        case wrongColor
        case illegal
        case promotionRequired
    }
}
