import Foundation

protocol PieceMechanics {
    func reachingSquares(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard
    func moves(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard
}

extension PieceMechanics {
    /// Pseudo-legal destinations for a piece. Sliding, knight and king mechanics
    /// use their attacked squares; pawns override this to add forward moves.
    func moves(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard {
        reachingSquares(from: origins, occupiers: occupiers, color: color)
    }
}
