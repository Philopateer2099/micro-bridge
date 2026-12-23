import CoreGraphics

/// Where everything is in the pictures of the pad, as parts of the picture's width and height.
/// Written by tools/pad/app.py in the micro-bridge-site repository, with the pictures. Do not edit.
enum PadMap {
    /// Height over width.
    static let padShape: CGFloat = 0.9907
    static let keyShape: CGFloat = 1.0278
    static let agents: [CGRect] = [
        CGRect(x: 0.3282, y: 0.1244, width: 0.1653, height: 0.1737),
        CGRect(x: 0.5065, y: 0.1244, width: 0.1653, height: 0.1737),
        CGRect(x: 0.1485, y: 0.3000, width: 0.1677, height: 0.1739),
        CGRect(x: 0.3275, y: 0.3000, width: 0.1659, height: 0.1739),
        CGRect(x: 0.5065, y: 0.3000, width: 0.1659, height: 0.1739),
        CGRect(x: 0.6838, y: 0.3000, width: 0.1677, height: 0.1739),
    ]
    /// The square of the picture that each Agent Key's lamp lights.
    static let lights: [CGRect] = [
        CGRect(x: 0.2252, y: 0.0266, width: 0.3727, height: 0.3762),
        CGRect(x: 0.4022, y: 0.0266, width: 0.3727, height: 0.3762),
        CGRect(x: 0.0466, y: 0.2022, width: 0.3727, height: 0.3762),
        CGRect(x: 0.2252, y: 0.2022, width: 0.3727, height: 0.3762),
        CGRect(x: 0.4022, y: 0.2022, width: 0.3727, height: 0.3762),
        CGRect(x: 0.5807, y: 0.2022, width: 0.3727, height: 0.3762),
    ]
    static let keys: [String: CGRect] = [
        "ACT06": CGRect(x: 0.1471, y: 0.4770, width: 0.1684, height: 0.1741),
        "ACT07": CGRect(x: 0.3269, y: 0.4770, width: 0.1666, height: 0.1741),
        "ACT08": CGRect(x: 0.5066, y: 0.4770, width: 0.1666, height: 0.1741),
        "ACT09": CGRect(x: 0.6846, y: 0.4770, width: 0.1684, height: 0.1741),
        "WIDE": CGRect(x: 0.3262, y: 0.6555, width: 0.3476, height: 0.1743),
        "ACT12": CGRect(x: 0.6853, y: 0.6555, width: 0.1690, height: 0.1743),
    ]
    /// The middle of the top of each lower key, where its picture is printed.
    static let faces: [String: CGPoint] = [
        "ACT06": CGPoint(x: 0.2311, y: 0.5610),
        "ACT07": CGPoint(x: 0.4104, y: 0.5610),
        "ACT08": CGPoint(x: 0.5896, y: 0.5610),
        "ACT09": CGPoint(x: 0.7689, y: 0.5610),
        "WIDE": CGPoint(x: 0.5000, y: 0.7399),
        "ACT12": CGPoint(x: 0.7699, y: 0.7399),
    ]
    static let dial = CGRect(x: 0.1487, y: 0.1140, width: 0.1676, height: 0.1871)
    static let stick = CGRect(x: 0.6833, y: 0.1204, width: 0.1668, height: 0.1845)
    static let layerButton = CGRect(x: 0.1499, y: 0.6720, width: 0.1659, height: 0.1646)
    /// The flat top of a key on its own, and its middle.
    static let keyTop = CGRect(x: 0.2645, y: 0.1975, width: 0.4717, height: 0.4510)
    static let keyFace = CGPoint(x: 0.5000, y: 0.4226)
}
