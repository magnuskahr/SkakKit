protocol SlidingPieceMechanics: PieceMechanics { }

extension SlidingPieceMechanics {
    /// Find the possible attacks on a rank.
    ///
    /// So given the following board, where R is the white rook and ? is some undefined piece:
    /// ```
    /// 00000000
    /// 00000000
    /// 00000000
    /// 000R00?0
    /// 00000000
    /// 00000000
    /// 00000000
    /// 00000000
    /// ```
    /// The possible attacks will be given on a board:
    /// ```
    /// 00000000
    /// 00000000
    /// 00000000
    /// 11101110
    /// 00000000
    /// 00000000
    /// 00000000
    /// 00000000
    /// ```
    /// Take notice that:
    /// * the R is 0 as its not a valid move,
    /// * the ? is 1 as it can possible be attacked, you have to manage yourself if its the same color or not
    /// * To the right of the ? is not reachable
    ///
    /// - Parameters:
    ///   - occupied: bitboard with occupiers
    ///   - attackers: bitboard with attackers
    /// - Returns: bitboard with sliding rank attacks
    func rankAttacks(occupied: Bitboard, attackers: Bitboard) -> Bitboard {
        slidingAttacks(
            occupied: occupied,
            attackers: attackers,
            directions: [(1, 0), (-1, 0)]
        )
    }

    func fileAttacks(occupied: Bitboard, attackers: Bitboard) -> Bitboard {
        slidingAttacks(
            occupied: occupied,
            attackers: attackers,
            directions: [(0, 1), (0, -1)]
        )
    }

    func diagonalAttacks(occupied: Bitboard, attackers: Bitboard) -> Bitboard {
        slidingAttacks(
            occupied: occupied,
            attackers: attackers,
            directions: [(1, 1), (1, -1), (-1, 1), (-1, -1)]
        )
    }

    /// Hyperbola Quintessence-style ray attacks toward the right side of the board.
    /// This implementation walks each attacker's ray individually, which avoids
    /// cross-rank carry/overflow bugs when several attackers share a bitboard.
    ///
    /// - Parameters:
    ///   - occupied: the board with pieces that can block or be captured
    ///   - attackers: the board to find attacking squares of
    /// - Returns: A bitboard with reachable squares to the right on the board, limited by occupiers
    func hyperbola(occupied: Bitboard, attackers: Bitboard) -> Bitboard {
        slidingAttacks(
            occupied: occupied,
            attackers: attackers,
            directions: [(1, 0)]
        )
    }
}

/// Generates sliding attacks one attacker at a time.
/// Attacker bits in `occupied` are ignored so callers can pass either full occupancy
/// or occupancy with the attackers already removed.
private func slidingAttacks(
    occupied: Bitboard,
    attackers: Bitboard,
    directions: [(Int, Int)]
) -> Bitboard {
    let blockers = occupied & ~attackers
    var result: UInt64 = 0
    var remaining = attackers.rawValue

    while remaining != 0 {
        let square = remaining.trailingZeroBitCount
        remaining &= remaining - 1

        let startFile = square % 8
        let startRank = square / 8

        for (fileDelta, rankDelta) in directions {
            var file = startFile + fileDelta
            var rank = startRank + rankDelta

            while (0..<8).contains(file) && (0..<8).contains(rank) {
                let bit: UInt64 = 1 << (rank * 8 + file)
                result |= bit
                if blockers.rawValue & bit != 0 {
                    break
                }
                file += fileDelta
                rank += rankDelta
            }
        }
    }

    return Bitboard(rawValue: result)
}
