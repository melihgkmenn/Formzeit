import SwiftUI

enum DialCollection: String, CaseIterable, Identifiable {
  case nature, geometry, sky, mechanics, texture
  var id: String { rawValue }
  var title: LocalizedStringResource {
    switch self {
    case .nature: "Doğa"
    case .geometry: "Geometri"
    case .sky: "Gökyüzü"
    case .mechanics: "Mekanik"
    case .texture: "Doku"
    }
  }
}

extension DialForm {
  var collection: DialCollection {
    switch self {
    case .mountain, .lotus, .dune, .fern, .pinecone, .honeycomb, .shell, .bloom, .tide, .ripple: .nature
    case .cushion, .hexagon, .octagon, .cube, .pinwheel, .maze, .origami, .pleat, .prism, .vortex: .geometry
    case .saturn, .constellation, .nova, .crescent, .aurora, .lunar, .comet, .orbit, .eclipse, .solaris: .sky
    case .gear, .turbine, .compass, .gimbal, .rotor, .vault, .record, .chronograph, .classic, .spiral: .mechanics
    case .quilt, .pebble, .scallop, .flute, .chain, .mosaic, .ribbon, .steps, .arcade, .weave: .texture
    }
  }
}

enum DialForm: String, CaseIterable, Identifiable, Codable {
  case spiral, saturn, gear, lotus, cube, quilt, mountain, prism, record, honeycomb
  case orbit, tide, cushion, compass, fern, nova, maze, pebble, turbine, bloom
  case lunar, vortex, arcade, chronograph, dune, pinwheel, constellation, ripple, mosaic, rotor
  case shell, eclipse, octagon, pleat, chain, gimbal, origami, aurora, pinecone, steps
  case solaris, ribbon, hexagon, comet, vault, flute, weave, crescent, scallop, classic
  var id: String { rawValue }
  var title: LocalizedStringResource {
    switch self {
    case .spiral: "Spiral"
    case .orbit: "Yörünge"
    case .tide: "Dalga"
    case .pleat: "Pili"
    case .bloom: "Çiçek"
    case .prism: "Prizma"
    case .eclipse: "Tutulma"
    case .ripple: "Damla"
    case .solaris: "Işın"
    case .weave: "Örgü"
    case .vortex: "Girdap"
    case .classic: "Klasik"
    case .mountain: "Zirve"
    case .lotus: "Lotus"
    case .dune: "Kumul"
    case .fern: "Eğrelti"
    case .pinecone: "Kozalak"
    case .honeycomb: "Petek"
    case .shell: "Denizkabuğu"
    case .cushion: "Yastık"
    case .hexagon: "Altıgen"
    case .octagon: "Sekizgen"
    case .cube: "Küp"
    case .pinwheel: "Fırıldak"
    case .maze: "Labirent"
    case .origami: "Origami"
    case .saturn: "Satürn"
    case .constellation: "Takımyıldız"
    case .nova: "Nova"
    case .crescent: "Hilal"
    case .aurora: "Kutup ışığı"
    case .lunar: "Ay evreleri"
    case .comet: "Kuyruklu yıldız"
    case .gear: "Dişli"
    case .turbine: "Türbin"
    case .compass: "Pusula"
    case .gimbal: "Jiroskop"
    case .rotor: "Pervane"
    case .vault: "Kasa"
    case .record: "Plak"
    case .chronograph: "Kronograf"
    case .quilt: "Kapitone"
    case .pebble: "Çakıl"
    case .scallop: "Pul"
    case .flute: "Oluk"
    case .chain: "Zincir"
    case .mosaic: "Mozaik"
    case .ribbon: "Kurdele"
    case .steps: "Basamak"
    case .arcade: "Kemer"
    }
  }
  var signature: DialStyle {
    switch self {
    case .spiral: .solar
    case .orbit: .graphite
    case .tide: .lagoon
    case .pleat: .lilac
    case .bloom: .rose
    case .prism: .cobalt
    case .eclipse: .burgundy
    case .ripple: .sky
    case .solaris: .tangerine
    case .weave: .forest
    case .vortex: .plum
    case .classic: .ivory
    case .mountain: .ocean
    case .lotus: .blush
    case .dune: .sand
    case .fern: .forest
    case .pinecone: .olive
    case .honeycomb: .solar
    case .shell: .peach
    case .cushion: .graphite
    case .hexagon: .lagoon
    case .octagon: .ivory
    case .cube: .cobalt
    case .pinwheel: .tangerine
    case .maze: .pistachio
    case .origami: .lilac
    case .saturn: .sand
    case .constellation: .ocean
    case .nova: .plum
    case .crescent: .cobalt
    case .aurora: .lagoon
    case .lunar: .graphite
    case .comet: .burgundy
    case .gear: .graphite
    case .turbine: .sky
    case .compass: .terracotta
    case .gimbal: .cobalt
    case .rotor: .pistachio
    case .vault: .forest
    case .record: .burgundy
    case .chronograph: .porcelain
    case .quilt: .rose
    case .pebble: .lagoon
    case .scallop: .sky
    case .flute: .ivory
    case .chain: .plum
    case .mosaic: .terracotta
    case .ribbon: .blush
    case .steps: .sand
    case .arcade: .olive
    }
  }
}
