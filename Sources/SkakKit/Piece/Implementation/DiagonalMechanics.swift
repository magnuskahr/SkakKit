import Foundation

struct DiagonalMechanics: SlidingPieceMechanics {
    func reachingSquares(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard {
        diagonalAttacks(occupied: occupiers, attackers: origins)
    }
}
