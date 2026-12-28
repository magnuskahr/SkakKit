import Foundation

public enum PieceIdentifier: Hashable, CaseIterable {
    case pawn, rook, bishop, knight, king, queen

    public var representation: String {
        switch self {
        case .bishop: return "b"
        case .rook: return "r"
        case .pawn: return "p"
        case .knight: return "n"
        case .queen: return "q"
        case .king: return "k"
        }
    }
}
