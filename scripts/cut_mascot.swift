// Découpe la planche de la mascotte (docs/mascotte-bento.png) en une image par
// pose, rangées dans Resources/Assets.xcassets/Mascotte/.
//
//   swift scripts/cut_mascot.swift docs/mascotte-bento.png Resources/Assets.xcassets/Mascotte
//
// Chaque pose est la plus grande forme d'un seul tenant dans sa zone : les
// petits symboles flottants (Zzz, ?, cœurs, notes) sont écartés, l'app dessine
// ses propres effets par-dessus. Toutes les poses sont posées sur une toile
// carrée commune, centrées et alignées en bas, à la MÊME échelle : la mascotte
// garde sa taille et sa place quand elle change de pose.
//
// La pose de repos sert aussi d'icône (barre des menus, onglet des écrans
// sans encoche) : `mascotte-icone`, recadrée au plus près, 18 pt de haut en
// 1x, 2x et 3x.
import AppKit

/// Nom de l'image → zone de la planche (x0, y0, x1, y1, en pixels, origine en haut à gauche).
let poses: [(String, (Int, Int, Int, Int))] = [
    ("mascotte-repos",        (418,  86,  594, 241)),
    ("mascotte-approuve",     (634,  89,  833, 265)),
    ("mascotte-salut",        (845, 105, 1032, 243)),
    ("mascotte-yeux-fermes",  (1062, 95, 1239, 248)),
    ("mascotte-interroge",    (1286, 94, 1460, 248)),
    ("mascotte-somnole",      (408, 313,  589, 460)),
    ("mascotte-etincelle",    (631, 315,  797, 463)),
    ("mascotte-cachee",       (1301, 297, 1444, 473)),
    ("mascotte-contente",     (36,  526,  207, 672)),
    ("mascotte-clin-oeil",    (272, 524,  442, 672)),
    ("mascotte-surprise",     (690, 522,  858, 668)),
    ("mascotte-stress",       (1096, 530, 1253, 665)),
    ("mascotte-allongee",     (1312, 550, 1494, 664)),
    ("mascotte-danse",        (261, 733,  424, 874)),
    ("mascotte-concentree",   (882, 719, 1079, 880)),
    ("mascotte-nettoie",      (1126, 728, 1330, 884)),
]
let iconPose = "mascotte-repos"
let iconHeight = 18 // points
let canvas = 220   // côté de la toile commune, en pixels de la planche
let output = 128   // côté de l'image finale

let args = CommandLine.arguments
guard args.count == 3 else { print("usage: cut_mascot.swift planche.png dossier"); exit(1) }
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[1]) as CFURL, nil)!
let sheet = CGImageSourceCreateImageAtIndex(src, 0, nil)!
let w = sheet.width, h = sheet.height
var px = [UInt8](repeating: 0, count: w * h * 4)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let info = CGImageAlphaInfo.premultipliedLast.rawValue
CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
          space: space, bitmapInfo: info)!
    .draw(sheet, in: CGRect(x: 0, y: 0, width: w, height: h))

let outDir = URL(fileURLWithPath: args[2])
let fm = FileManager.default
try? fm.createDirectory(at: outDir, withIntermediateDirectories: true)
try #"{"info":{"author":"xcode","version":1}}"#.write(
    to: outDir.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)

for (name, box) in poses {
    let (bx0, by0, bx1, by1) = box
    // Formes d'un seul tenant dans la zone (voisinage 8). Le seuil d'opacité
    // évite que le halo d'anticrénelage relie deux formes voisines.
    var label = [Int](repeating: 0, count: w * h)
    var best: [Int] = []
    var next = 1
    for y in by0...by1 { for x in bx0...bx1 {
        let s = y * w + x
        guard px[s * 4 + 3] > 40, label[s] == 0 else { continue }
        var stack = [s], members: [Int] = []
        label[s] = next
        while let p = stack.popLast() {
            members.append(p)
            let cx = p % w, cy = p / w
            for dy in -1...1 { for dx in -1...1 {
                let nx = cx + dx, ny = cy + dy
                guard nx >= 0, ny >= 0, nx < w, ny < h else { continue }
                let q = ny * w + nx
                if label[q] == 0 && px[q * 4 + 3] > 40 { label[q] = next; stack.append(q) }
            }}
        }
        if members.count > best.count { best = members }
        next += 1
    }}
    // On rend le halo écarté par le seuil : tout pixel à 2 px de la forme.
    var keep = Set<Int>()
    for p in best {
        let cx = p % w, cy = p / w
        for dy in -2...2 { for dx in -2...2 {
            let nx = cx + dx, ny = cy + dy
            guard nx >= 0, ny >= 0, nx < w, ny < h else { continue }
            let q = ny * w + nx
            if px[q * 4 + 3] > 0 { keep.insert(q) }
        }}
    }
    var x0 = w, y0 = h, x1 = 0, y1 = 0
    for p in keep { x0 = min(x0, p % w); x1 = max(x1, p % w); y0 = min(y0, p / w); y1 = max(y1, p / w) }
    let bw = x1 - x0 + 1, bh = y1 - y0 + 1
    precondition(bw <= canvas && bh <= canvas, "\(name) dépasse la toile")

    // Toile commune : centrée horizontalement, posée en bas (marge de 4 px).
    var out = [UInt8](repeating: 0, count: canvas * canvas * 4)
    let ox = (canvas - bw) / 2, oy = canvas - 4 - bh
    for p in keep {
        let tx = p % w - x0 + ox, ty = p / w - y0 + oy
        for c in 0..<4 { out[(ty * canvas + tx) * 4 + c] = px[p * 4 + c] }
    }
    let full = CGContext(data: &out, width: canvas, height: canvas, bitsPerComponent: 8,
                         bytesPerRow: canvas * 4, space: space, bitmapInfo: info)!.makeImage()!
    let small = CGContext(data: nil, width: output, height: output, bitsPerComponent: 8,
                          bytesPerRow: 0, space: space, bitmapInfo: info)!
    small.interpolationQuality = .high
    small.draw(full, in: CGRect(x: 0, y: 0, width: output, height: output))

    let set = outDir.appendingPathComponent("\(name).imageset")
    try? fm.createDirectory(at: set, withIntermediateDirectories: true)
    let rep = NSBitmapImageRep(cgImage: small.makeImage()!)
    try rep.representation(using: .png, properties: [:])!.write(to: set.appendingPathComponent("\(name).png"))
    try """
    {"images":[{"filename":"\(name).png","idiom":"universal"}],"info":{"author":"xcode","version":1}}
    """.write(to: set.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
    print("\(name): \(bw)×\(bh)")

    if name == iconPose {
        // Icône : la forme seule, sans la toile commune.
        let tight = full.cropping(to: CGRect(x: ox, y: oy, width: bw, height: bh))!
        let iconSet = outDir.appendingPathComponent("mascotte-icone.imageset")
        try? fm.createDirectory(at: iconSet, withIntermediateDirectories: true)
        var entries: [String] = []
        for scale in 1...3 {
            let ih = iconHeight * scale
            let iw = Int((Double(bw) * Double(ih) / Double(bh)).rounded())
            let ctx = CGContext(data: nil, width: iw, height: ih, bitsPerComponent: 8,
                                bytesPerRow: 0, space: space, bitmapInfo: info)!
            ctx.interpolationQuality = .high
            ctx.draw(tight, in: CGRect(x: 0, y: 0, width: iw, height: ih))
            let file = "mascotte-icone@\(scale)x.png"
            try NSBitmapImageRep(cgImage: ctx.makeImage()!)
                .representation(using: .png, properties: [:])!
                .write(to: iconSet.appendingPathComponent(file))
            entries.append(#"{"filename":"\#(file)","idiom":"universal","scale":"\#(scale)x"}"#)
        }
        try """
        {"images":[\(entries.joined(separator: ","))],"info":{"author":"xcode","version":1}}
        """.write(to: iconSet.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
    }
}
