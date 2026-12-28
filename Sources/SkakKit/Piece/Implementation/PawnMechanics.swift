import Foundation

struct PawnMechanics: PieceMechanics {

    /// Pawn attack squares. Used for captures and check detection.
    func reachingSquares(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard {
        switch color {
        case .black: return attacksDown(on: origins)
        case .white: return attacksUp(on: origins)
        }
    }

    /// Pawn moves: forward pushes, double pushes from the starting rank, and captures.
    func moves(from origins: Bitboard, occupiers: Bitboard, color: Color) -> Bitboard {
        let captures = reachingSquares(from: origins, occupiers: occupiers, color: color) & occupiers
        switch color {
        case .white:
            let oneStep = (origins << 8) & ~occupiers
            let startRank = origins & Bitboard(rawValue: 0x000000000000FF00)
            let twoStep = (((startRank << 8) & ~occupiers) << 8) & ~occupiers
            return oneStep | twoStep | captures
        case .black:
            let oneStep = (origins >> 8) & ~occupiers
            let startRank = origins & Bitboard(rawValue: 0x00FF000000000000)
            let twoStep = (((startRank >> 8) & ~occupiers) >> 8) & ~occupiers
            return oneStep | twoStep | captures
        }
    }

    func attacksUp(on board: Bitboard) -> Bitboard {
        let rightAttack = board << 9 & ~Bitboard.Masks.fileA
        let leftAttack = board << 7 & ~Bitboard.Masks.fileH

        return leftAttack | rightAttack
    }

    func attacksDown(on board: Bitboard) -> Bitboard {
        let rightAttack = board >> 9 & ~Bitboard.Masks.fileH
        let leftAttack = board >> 7 & ~Bitboard.Masks.fileA

        return leftAttack | rightAttack
    }
}
