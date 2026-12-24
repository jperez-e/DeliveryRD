class_name Pal
## Paleta tropical compartida por el mundo y la interfaz.
const TINTA := Color("0c2033")
const MARINO := Color("143350")
const TURQUESA := Color("14b8a6")
const CORAL := Color("ff5d4d")
const SOL := Color("ffc531")
const CREMA := Color("fff3dc")
const MANGO := Color("ff9a2e")
const VERDE := Color("35b05a")
const CASAS := [Color("ff8f6b"), Color("ffd166"), Color("5ec5b6"), Color("7fb8f0"), Color("f7a6c1"), Color("b6dd7a"), Color("fff0d0"), Color("e9785f"), Color("8fd4e8"), Color("d6a4e8"), Color("ffb347"), Color("f4e285")]
const TECHOS := [Color("b9533c"), Color("8f9aa3"), Color("a8b4bb"), Color("c46a45"), Color("5f7f8c"), Color("9c4a3a")]
const EDIF := [Color("e8dcc6"), Color("cfe0e6"), Color("f2c9a1"), Color("dfe7d2"), Color("e3b7a0"), Color("b9cfd8"), Color("f3e3b3")]
const CARROS := [Color("d8433b"), Color("f2f2ee"), Color("2f6fb5"), Color("f0b52e"), Color("3a4550"), Color("5f9e8f"), Color("9aa4ab"), Color("7c2f3e"), Color("e97f3a")]
const ASFALTO := Color("4b5058")
const ASFALTO2 := Color("575c63")
const ACERA := Color("c9c1b1")
const ACERA2 := Color("a89f90")
const GRAMA := Color("7fb352")
const GRAMA2 := Color("6da047")
const TIERRA := Color("b98d5e")
const ARENA := Color("f1dca6")
const CONCRETO := Color("a9a79f")
const PINTURA := Color("f4f1e4")
const AMARILLO := Color("f3c23c")
const MADERA := Color("9a6b42")
const TRONCO := Color("8a6a4c")
const HOJA := Color("4a9b45")
const HOJA2 := Color("3c8840")
const VIDRIO := Color(0.35, 0.5, 0.6, 0.7)
const VIDRIO2 := Color(0.42, 0.58, 0.68, 0.9)
const VIDRIO0 := Color(0.3, 0.42, 0.52, 1.0)
const METAL := Color("6d757c")
const NEGRO := Color("23272b")

static func glow(col: Color) -> Color: return Color(col.r, col.g, col.b, 0.3)
