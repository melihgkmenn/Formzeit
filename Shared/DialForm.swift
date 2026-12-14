import SwiftUI

enum DialCollection: String, CaseIterable, Identifiable {
  case suede, glass, architecture, botany, deco
  case nature, geometry, sky, mechanics, texture
  var id: String { rawValue }
  var title: LocalizedStringResource {
    switch self {
    case .suede: "Süet"
    case .glass: "Cam"
    case .architecture: "Mimari"
    case .botany: "Botanik"
    case .deco: "Art Deco"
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
    case .saddle, .tuck, .suedeFan, .lozenge, .patch, .suedeWave, .suedeBelt, .suedePetal, .suedeLoop, .suedeFold: .suede
    case .lens, .droplets, .ice, .porthole, .bubble, .vitrail, .hourglass, .marble, .glacier, .optics: .glass
    case .colonnade, .dome, .bridge, .terrace, .skyline, .spiralStair, .portal, .pyramid, .viaduct, .pavilion: .architecture
    case .daisy, .agave, .ginkgo, .sunflower, .tulip, .oliveBranch, .waterlily, .palm, .dandelion, .iris: .botany
    case .chevron, .sunrise, .piano, .jewel, .labrys, .monument, .harlequin, .fountain, .medallion: .deco
    case .mountain, .lotus, .dune, .fern, .pinecone, .honeycomb, .shell, .bloom, .tide, .ripple: .nature
    case .cushion, .hexagon, .octagon, .cube, .pinwheel, .maze, .origami, .pleat, .prism, .vortex: .geometry
    case .saturn, .constellation, .nova, .crescent, .aurora, .lunar, .comet, .orbit, .eclipse, .solaris: .sky
    case .gear, .turbine, .compass, .gimbal, .rotor, .vault, .record, .chronograph, .classic, .spiral: .mechanics
    case .quilt, .pebble, .scallop, .flute, .chain, .mosaic, .ribbon, .steps, .arcade, .weave: .texture
    }
  }
}

enum DialForm: String, CaseIterable, Identifiable, Codable {
  case saddle, lens, colonnade, daisy, chevron
  case tuck, droplets, dome, agave, sunrise
  case suedeFan, ice, bridge, ginkgo, piano
  case lozenge, porthole, terrace, sunflower, jewel
  case patch, bubble, skyline, tulip, labrys
  case suedeWave, vitrail, spiralStair, oliveBranch, monument
  case suedeBelt, hourglass, portal, waterlily, harlequin
  case suedePetal, marble, pyramid, palm, fountain
  case suedeLoop, glacier, viaduct, dandelion, medallion
  case suedeFold, optics, pavilion, iris
  case spiral, saturn, gear, lotus, cube, quilt, mountain, prism, record, honeycomb
  case orbit, tide, cushion, compass, fern, nova, maze, pebble, turbine, bloom
  case lunar, vortex, arcade, chronograph, dune, pinwheel, constellation, ripple, mosaic, rotor
  case shell, eclipse, octagon, pleat, chain, gimbal, origami, aurora, pinecone, steps
  case solaris, ribbon, hexagon, comet, vault, flute, weave, crescent, scallop, classic
  var id: String { rawValue }
  var title: LocalizedStringResource {
    switch self {
    case .saddle: "Eyer"
    case .tuck: "Nervür"
    case .suedeFan: "Yelpaze"
    case .lozenge: "Baklava"
    case .patch: "Yama"
    case .suedeWave: "Kıvrım"
    case .suedeBelt: "Kemer tokası"
    case .suedePetal: "Yonca"
    case .suedeLoop: "Halka"
    case .suedeFold: "Zarf"
    case .lens: "Mercek"
    case .droplets: "Çiy"
    case .ice: "Buz"
    case .porthole: "Lomboz"
    case .bubble: "Köpük"
    case .vitrail: "Vitray"
    case .hourglass: "Kum saati"
    case .marble: "Bilye"
    case .glacier: "Buzul"
    case .optics: "Optik"
    case .colonnade: "Sütunlar"
    case .dome: "Kubbe"
    case .bridge: "Köprü"
    case .terrace: "Teras"
    case .skyline: "Silüet"
    case .spiralStair: "Merdiven"
    case .portal: "Geçit"
    case .pyramid: "Piramit"
    case .viaduct: "Su kemeri"
    case .pavilion: "Köşk"
    case .daisy: "Papatya"
    case .agave: "Agav"
    case .ginkgo: "Mabet ağacı"
    case .sunflower: "Ayçiçeği"
    case .tulip: "Lale"
    case .oliveBranch: "Zeytin dalı"
    case .waterlily: "Nilüfer"
    case .palm: "Palmiye"
    case .dandelion: "Karahindiba"
    case .iris: "Süsen"
    case .chevron: "Şevron"
    case .sunrise: "Şafak"
    case .piano: "Piyano"
    case .jewel: "Mücevher"
    case .labrys: "Kanatlar"
    case .monument: "Anıt"
    case .harlequin: "Alacalı"
    case .fountain: "Fıskiye"
    case .medallion: "Madalyon"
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
    case .saddle: .terracotta
    case .tuck: .sand
    case .suedeFan: .burgundy
    case .lozenge: .olive
    case .patch: .graphite
    case .suedeWave: .rose
    case .suedeBelt: .sky
    case .suedePetal: .forest
    case .suedeLoop: .plum
    case .suedeFold: .peach
    case .lens: .sky
    case .droplets: .lagoon
    case .ice: .porcelain
    case .porthole: .ocean
    case .bubble: .lilac
    case .vitrail: .cobalt
    case .hourglass: .sand
    case .marble: .pistachio
    case .glacier: .sky
    case .optics: .rose
    case .colonnade: .ivory
    case .dome: .lagoon
    case .bridge: .graphite
    case .terrace: .sand
    case .skyline: .burgundy
    case .spiralStair: .olive
    case .portal: .plum
    case .pyramid: .solar
    case .viaduct: .terracotta
    case .pavilion: .ocean
    case .daisy: .blush
    case .agave: .forest
    case .ginkgo: .pistachio
    case .sunflower: .solar
    case .tulip: .rose
    case .oliveBranch: .olive
    case .waterlily: .lagoon
    case .palm: .tangerine
    case .dandelion: .sky
    case .iris: .lilac
    case .chevron: .ocean
    case .sunrise: .tangerine
    case .piano: .graphite
    case .jewel: .burgundy
    case .labrys: .cobalt
    case .monument: .ivory
    case .harlequin: .plum
    case .fountain: .lagoon
    case .medallion: .terracotta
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
