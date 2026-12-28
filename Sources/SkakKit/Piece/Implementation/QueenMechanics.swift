import Foundation

struct QueenMechanics: SlidingPieceMechanics {
    func reachingSquares(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard {
        let straight = rankAttacks(occupied: occupiers, attackers: origins)
            | fileAttacks(occupied: occupiers, attackers: origins)
        let diagonal = diagonalAttacks(occupied: occupiers, attackers: origins)
        return straight | diagonal
    }
}
