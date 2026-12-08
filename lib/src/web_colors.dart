// The X11Colors values keep the names CSS uses, such as MediumSpringGreen.
// ignore_for_file: constant_identifier_names

import 'dart:ui';

/// Looks up [X11Colors] by their CSS color names, and gives each one its CSS
/// name and its [Color].
///
/// See <https://en.wikipedia.org/wiki/Web_colors>.
extension WebColors on X11Colors {
  /// Returns the [X11Colors] value whose CSS color name is [name].
  ///
  /// The match ignores case, so `'MediumSpringGreen'` and
  /// `'mediumspringgreen'` give the same color. Returns [X11Colors.White]
  /// for an empty string, and [X11Colors.None] for an unknown name.
  static X11Colors of(String name) {
    if (name.isEmpty) {
      return X11Colors.White;
    }
    for (final webColor in X11Colors.values) {
      if (webColor.name == name.toLowerCase()) {
        return webColor;
      }
    }
    return X11Colors.None;
  }

  /// The CSS color name of this color, in lowercase, such as
  /// `'mediumspringgreen'`. [X11Colors.None] is named `'none'`.
  String get name {
    switch (this) {
      // Pink colors
      case X11Colors.MediumVioletRed:
        return 'mediumvioletred';
      case X11Colors.DeepPink:
        return 'deeppink';
      case X11Colors.PaleVioletRed:
        return 'palevioletred';
      case X11Colors.HotPink:
        return 'hotpink';
      case X11Colors.LightPink:
        return 'lightpink';
      case X11Colors.Pink:
        return 'pink';

      // Red colors
      case X11Colors.DarkRed:
        return 'darkred';
      case X11Colors.Red:
        return 'red';
      case X11Colors.Firebrick:
        return 'firebrick';
      case X11Colors.Crimson:
        return 'crimson';
      case X11Colors.IndianRed:
        return 'indianred';
      case X11Colors.LightCoral:
        return 'lightcoral';
      case X11Colors.Salmon:
        return 'salmon';
      case X11Colors.DarkSalmon:
        return 'darksalmon';
      case X11Colors.LightSalmon:
        return 'lightsalmon';

      // Orange colors
      case X11Colors.OrangeRed:
        return 'orangered';
      case X11Colors.Tomato:
        return 'tomato';
      case X11Colors.DarkOrange:
        return 'darkorange';
      case X11Colors.Coral:
        return 'coral';
      case X11Colors.Orange:
        return 'orange';

      // Yellow colors
      case X11Colors.DarkKhaki:
        return 'darkkhaki';
      case X11Colors.Gold:
        return 'gold';
      case X11Colors.Khaki:
        return 'khaki';
      case X11Colors.PeachPuff:
        return 'peachpuff';
      case X11Colors.Yellow:
        return 'yellow';
      case X11Colors.PaleGoldenrod:
        return 'palegoldenrod';
      case X11Colors.Moccasin:
        return 'moccasin';
      case X11Colors.PapayaWhip:
        return 'papayawhip';
      case X11Colors.LightGoldenrodYellow:
        return 'lightgoldenrodyellow';
      case X11Colors.LemonChiffon:
        return 'lemonchiffon';
      case X11Colors.LightYellow:
        return 'lightyellow';

      // Brown colors
      case X11Colors.Maroon:
        return 'maroon';
      case X11Colors.Brown:
        return 'brown';
      case X11Colors.SaddleBrown:
        return 'saddlebrown';
      case X11Colors.Sienna:
        return 'sienna';
      case X11Colors.Chocolate:
        return 'chocolate';
      case X11Colors.DarkGoldenrod:
        return 'darkgoldenrod';
      case X11Colors.Peru:
        return 'peru';
      case X11Colors.RosyBrown:
        return 'rosybrown';
      case X11Colors.Goldenrod:
        return 'goldenrod';
      case X11Colors.SandyBrown:
        return 'sandybrown';
      case X11Colors.Tan:
        return 'tan';
      case X11Colors.Burlywood:
        return 'burlywood';
      case X11Colors.Wheat:
        return 'wheat';
      case X11Colors.NavajoWhite:
        return 'navajowhite';
      case X11Colors.Bisque:
        return 'bisque';
      case X11Colors.BlanchedAlmond:
        return 'blanchedalmond';
      case X11Colors.Cornsilk:
        return 'cornsilk';

      // Green colors
      case X11Colors.DarkGreen:
        return 'darkgreen';
      case X11Colors.Green:
        return 'green';
      case X11Colors.DarkOliveGreen:
        return 'darkolivegreen';
      case X11Colors.ForestGreen:
        return 'forestgreen';
      case X11Colors.SeaGreen:
        return 'seagreen';
      case X11Colors.Olive:
        return 'olive';
      case X11Colors.OliveDrab:
        return 'olivedrab';
      case X11Colors.MediumSeaGreen:
        return 'mediumseagreen';
      case X11Colors.LimeGreen:
        return 'limegreen';
      case X11Colors.Lime:
        return 'lime';
      case X11Colors.SpringGreen:
        return 'springgreen';
      case X11Colors.MediumSpringGreen:
        return 'mediumspringgreen';
      case X11Colors.DarkSeaGreen:
        return 'darkseagreen';
      case X11Colors.MediumAquamarine:
        return 'mediumaquamarine';
      case X11Colors.YellowGreen:
        return 'yellowgreen';
      case X11Colors.LawnGreen:
        return 'lawngreen';
      case X11Colors.Chartreuse:
        return 'chartreuse';
      case X11Colors.LightGreen:
        return 'lightgreen';
      case X11Colors.GreenYellow:
        return 'greenyellow';
      case X11Colors.PaleGreen:
        return 'palegreen';

      // Cyan colors
      case X11Colors.Teal:
        return 'teal';
      case X11Colors.DarkCyan:
        return 'darkcyan';
      case X11Colors.LightSeaGreen:
        return 'lightseagreen';
      case X11Colors.CadetBlue:
        return 'cadetblue';
      case X11Colors.DarkTurquoise:
        return 'darkturquoise';
      case X11Colors.MediumTurquoise:
        return 'mediumturquoise';
      case X11Colors.Turquoise:
        return 'turquoise';
      case X11Colors.Aqua:
        return 'aqua';
      case X11Colors.Cyan:
        return 'cyan';
      case X11Colors.Aquamarine:
        return 'aquamarine';
      case X11Colors.PaleTurquoise:
        return 'paleturquoise';
      case X11Colors.LightCyan:
        return 'lightcyan';

      // Blue colors
      case X11Colors.Navy:
        return 'navy';
      case X11Colors.DarkBlue:
        return 'darkblue';
      case X11Colors.MediumBlue:
        return 'mediumblue';
      case X11Colors.Blue:
        return 'blue';
      case X11Colors.MidnightBlue:
        return 'midnightblue';
      case X11Colors.RoyalBlue:
        return 'royalblue';
      case X11Colors.SteelBlue:
        return 'steelblue';
      case X11Colors.DodgerBlue:
        return 'dodgerblue';
      case X11Colors.DeepSkyBlue:
        return 'deepskyblue';
      case X11Colors.CornflowerBlue:
        return 'cornflowerblue';
      case X11Colors.SkyBlue:
        return 'skyblue';
      case X11Colors.LightSkyBlue:
        return 'lightskyblue';
      case X11Colors.LightSteelBlue:
        return 'lightsteelblue';
      case X11Colors.LightBlue:
        return 'lightblue';
      case X11Colors.PowderBlue:
        return 'powderblue';

      // Purple violet and magenta colors
      case X11Colors.Indigo:
        return 'indigo';
      case X11Colors.Purple:
        return 'purple';
      case X11Colors.DarkMagenta:
        return 'darkmagenta';
      case X11Colors.DarkViolet:
        return 'darkviolet';
      case X11Colors.DarkSlateBlue:
        return 'darkslateblue';
      case X11Colors.BlueViolet:
        return 'blueviolet';
      case X11Colors.DarkOrchid:
        return 'darkorchid';
      case X11Colors.Fuchsia:
        return 'fuchsia';
      case X11Colors.Magenta:
        return 'magenta';
      case X11Colors.SlateBlue:
        return 'slateblue';
      case X11Colors.MediumSlateBlue:
        return 'mediumslateblue';
      case X11Colors.MediumOrchid:
        return 'mediumorchid';
      case X11Colors.MediumPurple:
        return 'mediumpurple';
      case X11Colors.Orchid:
        return 'orchid';
      case X11Colors.Violet:
        return 'violet';
      case X11Colors.Plum:
        return 'plum';
      case X11Colors.Thistle:
        return 'thistle';
      case X11Colors.Lavender:
        return 'lavender';

      // White colors
      case X11Colors.MistyRose:
        return 'mistyrose';
      case X11Colors.AntiqueWhite:
        return 'antiquewhite';
      case X11Colors.Linen:
        return 'linen';
      case X11Colors.Beige:
        return 'beige';
      case X11Colors.WhiteSmoke:
        return 'whitesmoke';
      case X11Colors.LavenderBlush:
        return 'lavenderblush';
      case X11Colors.OldLace:
        return 'oldlace';
      case X11Colors.AliceBlue:
        return 'aliceblue';
      case X11Colors.Seashell:
        return 'seashell';
      case X11Colors.GhostWhite:
        return 'ghostwhite';
      case X11Colors.Honeydew:
        return 'honeydew';
      case X11Colors.FloralWhite:
        return 'floralwhite';
      case X11Colors.Azure:
        return 'azure';
      case X11Colors.MintCream:
        return 'mintcream';
      case X11Colors.Snow:
        return 'snow';
      case X11Colors.Ivory:
        return 'ivory';
      case X11Colors.White:
        return 'white';

      // Gray and black colors
      case X11Colors.Black:
        return 'black';
      case X11Colors.DarkSlateGray:
        return 'darkslategray';
      case X11Colors.DimGray:
        return 'dimgray';
      case X11Colors.SlateGray:
        return 'slategray';
      case X11Colors.Gray:
        return 'gray';
      case X11Colors.LightSlateGray:
        return 'lightslategray';
      case X11Colors.DarkGray:
        return 'darkgray';
      case X11Colors.Silver:
        return 'silver';
      case X11Colors.LightGray:
        return 'lightgray';
      case X11Colors.Gainsboro:
        return 'gainsboro';

      // None
      case X11Colors.None:
        return 'none';
    }
  }

  /// The [Color] of this color, fully opaque.
  ///
  /// [X11Colors.None] gives white.
  Color get color => Color(x11ColorArgb(this));
}

/// The 32-bit ARGB value of [color], such as `0xFFFF0000` for red.
///
/// [X11Colors.None] gives white. This is for the package's own use and isn't
/// exported.
int x11ColorArgb(X11Colors color) {
  switch (color) {
    // Pink colors
    case X11Colors.MediumVioletRed:
      return 0xFFC71585;
    case X11Colors.DeepPink:
      return 0xFFFF1493;
    case X11Colors.PaleVioletRed:
      return 0xFFDB7093;
    case X11Colors.HotPink:
      return 0xFFFF69B4;
    case X11Colors.LightPink:
      return 0xFFFFB6C1;
    case X11Colors.Pink:
      return 0xFFFFC0CB;

    // Red colors
    case X11Colors.DarkRed:
      return 0xFF8B0000;
    case X11Colors.Red:
      return 0xFFFF0000;
    case X11Colors.Firebrick:
      return 0xFFB22222;
    case X11Colors.Crimson:
      return 0xFFDC143C;
    case X11Colors.IndianRed:
      return 0xFFCD5C5C;
    case X11Colors.LightCoral:
      return 0xFFF08080;
    case X11Colors.Salmon:
      return 0xFFFA8072;
    case X11Colors.DarkSalmon:
      return 0xFFE9967A;
    case X11Colors.LightSalmon:
      return 0xFFFFA07A;

    // Orange colors
    case X11Colors.OrangeRed:
      return 0xFFFF4500;
    case X11Colors.Tomato:
      return 0xFFFF6347;
    case X11Colors.DarkOrange:
      return 0xFFFF8C00;
    case X11Colors.Coral:
      return 0xFFFF7F50;
    case X11Colors.Orange:
      return 0xFFFFA500;

    // Yellow colors
    case X11Colors.DarkKhaki:
      return 0xFFBDB76B;
    case X11Colors.Gold:
      return 0xFFFFD700;
    case X11Colors.Khaki:
      return 0xFFF0E68C;
    case X11Colors.PeachPuff:
      return 0xFFFFDAB9;
    case X11Colors.Yellow:
      return 0xFFFFFF00;
    case X11Colors.PaleGoldenrod:
      return 0xFFEEE8AA;
    case X11Colors.Moccasin:
      return 0xFFFFE4B5;
    case X11Colors.PapayaWhip:
      return 0xFFFFEFD5;
    case X11Colors.LightGoldenrodYellow:
      return 0xFFFAFAD2;
    case X11Colors.LemonChiffon:
      return 0xFFFFFACD;
    case X11Colors.LightYellow:
      return 0xFFFFFFE0;

    // Brown colors
    case X11Colors.Maroon:
      return 0xFF800000;
    case X11Colors.Brown:
      return 0xFFA52A2A;
    case X11Colors.SaddleBrown:
      return 0xFF8B4513;
    case X11Colors.Sienna:
      return 0xFFA0522D;
    case X11Colors.Chocolate:
      return 0xFFD2691E;
    case X11Colors.DarkGoldenrod:
      return 0xFFB8860B;
    case X11Colors.Peru:
      return 0xFFCD853F;
    case X11Colors.RosyBrown:
      return 0xFFBC8F8F;
    case X11Colors.Goldenrod:
      return 0xFFDAA520;
    case X11Colors.SandyBrown:
      return 0xFFF4A460;
    case X11Colors.Tan:
      return 0xFFD2B48C;
    case X11Colors.Burlywood:
      return 0xFFDEB887;
    case X11Colors.Wheat:
      return 0xFFF5DEB3;
    case X11Colors.NavajoWhite:
      return 0xFFFFDEAD;
    case X11Colors.Bisque:
      return 0xFFFFE4C4;
    case X11Colors.BlanchedAlmond:
      return 0xFFFFEBCD;
    case X11Colors.Cornsilk:
      return 0xFFFFF8DC;

    // Green colors
    case X11Colors.DarkGreen:
      return 0xFF006400;
    case X11Colors.Green:
      return 0xFF008000;
    case X11Colors.DarkOliveGreen:
      return 0xFF556B2F;
    case X11Colors.ForestGreen:
      return 0xFF228B22;
    case X11Colors.SeaGreen:
      return 0xFF2E8B57;
    case X11Colors.Olive:
      return 0xFF808000;
    case X11Colors.OliveDrab:
      return 0xFF6B8E23;
    case X11Colors.MediumSeaGreen:
      return 0xFF3CB371;
    case X11Colors.LimeGreen:
      return 0xFF32CD32;
    case X11Colors.Lime:
      return 0xFF00FF00;
    case X11Colors.SpringGreen:
      return 0xFF00FF7F;
    case X11Colors.MediumSpringGreen:
      return 0xFF00FA9A;
    case X11Colors.DarkSeaGreen:
      return 0xFF8FBC8F;
    case X11Colors.MediumAquamarine:
      return 0xFF66CDAA;
    case X11Colors.YellowGreen:
      return 0xFF9ACD32;
    case X11Colors.LawnGreen:
      return 0xFF7CFC00;
    case X11Colors.Chartreuse:
      return 0xFF7FFF00;
    case X11Colors.LightGreen:
      return 0xFF90EE90;
    case X11Colors.GreenYellow:
      return 0xFFADFF2F;
    case X11Colors.PaleGreen:
      return 0xFF98FB98;

    // Cyan colors
    case X11Colors.Teal:
      return 0xFF008080;
    case X11Colors.DarkCyan:
      return 0xFF008B8B;
    case X11Colors.LightSeaGreen:
      return 0xFF20B2AA;
    case X11Colors.CadetBlue:
      return 0xFF5F9EA0;
    case X11Colors.DarkTurquoise:
      return 0xFF00CED1;
    case X11Colors.MediumTurquoise:
      return 0xFF48D1CC;
    case X11Colors.Turquoise:
      return 0xFF40E0D0;
    case X11Colors.Aqua:
      return 0xFF00FFFF;
    case X11Colors.Cyan:
      return 0xFF00FFFF;
    case X11Colors.Aquamarine:
      return 0xFF7FFFD4;
    case X11Colors.PaleTurquoise:
      return 0xFFAFEEEE;
    case X11Colors.LightCyan:
      return 0xFFE0FFFF;

    // Blue colors
    case X11Colors.Navy:
      return 0xFF000080;
    case X11Colors.DarkBlue:
      return 0xFF00008B;
    case X11Colors.MediumBlue:
      return 0xFF0000CD;
    case X11Colors.Blue:
      return 0xFF0000FF;
    case X11Colors.MidnightBlue:
      return 0xFF191970;
    case X11Colors.RoyalBlue:
      return 0xFF4169E1;
    case X11Colors.SteelBlue:
      return 0xFF4682B4;
    case X11Colors.DodgerBlue:
      return 0xFF1E90FF;
    case X11Colors.DeepSkyBlue:
      return 0xFF00BFFF;
    case X11Colors.CornflowerBlue:
      return 0xFF6495ED;
    case X11Colors.SkyBlue:
      return 0xFF87CEEB;
    case X11Colors.LightSkyBlue:
      return 0xFF87CEFA;
    case X11Colors.LightSteelBlue:
      return 0xFFB0C4DE;
    case X11Colors.LightBlue:
      return 0xFFADD8E6;
    case X11Colors.PowderBlue:
      return 0xFFB0E0E6;

    // Purple violet and magenta colors
    case X11Colors.Indigo:
      return 0xFF4B0082;
    case X11Colors.Purple:
      return 0xFF800080;
    case X11Colors.DarkMagenta:
      return 0xFF8B008B;
    case X11Colors.DarkViolet:
      return 0xFF9400D3;
    case X11Colors.DarkSlateBlue:
      return 0xFF483D8B;
    case X11Colors.BlueViolet:
      return 0xFF8A2BE2;
    case X11Colors.DarkOrchid:
      return 0xFF9932CC;
    case X11Colors.Fuchsia:
      return 0xFFFF00FF;
    case X11Colors.Magenta:
      return 0xFFFF00FF;
    case X11Colors.SlateBlue:
      return 0xFF6A5ACD;
    case X11Colors.MediumSlateBlue:
      return 0xFF7B68EE;
    case X11Colors.MediumOrchid:
      return 0xFFBA55D3;
    case X11Colors.MediumPurple:
      return 0xFF9370DB;
    case X11Colors.Orchid:
      return 0xFFDA70D6;
    case X11Colors.Violet:
      return 0xFFEE82EE;
    case X11Colors.Plum:
      return 0xFFDDA0DD;
    case X11Colors.Thistle:
      return 0xFFD8BFD8;
    case X11Colors.Lavender:
      return 0xFFE6E6FA;

    // White colors
    case X11Colors.MistyRose:
      return 0xFFFFE4E1;
    case X11Colors.AntiqueWhite:
      return 0xFFFAEBD7;
    case X11Colors.Linen:
      return 0xFFFAF0E6;
    case X11Colors.Beige:
      return 0xFFF5F5DC;
    case X11Colors.WhiteSmoke:
      return 0xFFF5F5F5;
    case X11Colors.LavenderBlush:
      return 0xFFFFF0F5;
    case X11Colors.OldLace:
      return 0xFFFDF5E6;
    case X11Colors.AliceBlue:
      return 0xFFF0F8FF;
    case X11Colors.Seashell:
      return 0xFFFFF5EE;
    case X11Colors.GhostWhite:
      return 0xFFF8F8FF;
    case X11Colors.Honeydew:
      return 0xFFF0FFF0;
    case X11Colors.FloralWhite:
      return 0xFFFFFAF0;
    case X11Colors.Azure:
      return 0xFFF0FFFF;
    case X11Colors.MintCream:
      return 0xFFF5FFFA;
    case X11Colors.Snow:
      return 0xFFFFFAFA;
    case X11Colors.Ivory:
      return 0xFFFFFFF0;
    case X11Colors.White:
      return 0xFFFFFFFF;

    // Gray and black colors
    case X11Colors.Black:
      return 0xFF000000;
    case X11Colors.DarkSlateGray:
      return 0xFF2F4F4F;
    case X11Colors.DimGray:
      return 0xFF696969;
    case X11Colors.SlateGray:
      return 0xFF708090;
    case X11Colors.Gray:
      return 0xFF808080;
    case X11Colors.LightSlateGray:
      return 0xFF778899;
    case X11Colors.DarkGray:
      return 0xFFA9A9A9;
    case X11Colors.Silver:
      return 0xFFC0C0C0;
    case X11Colors.LightGray:
      return 0xFFD3D3D3;
    case X11Colors.Gainsboro:
      return 0xFFDCDCDC;

    // None ( return White )
    case X11Colors.None:
      return 0xFFFFFFFF;
  }
}

/// The X11 color names that CSS uses, plus [None] for "not a color name".
///
/// Use [WebColors.of] to look one up by name, and its [WebColors.color]
/// getter to get the [Color].
///
/// See <https://en.wikipedia.org/wiki/X11_color_names>.
enum X11Colors {
  // Pink colors
  MediumVioletRed,
  DeepPink,
  PaleVioletRed,
  HotPink,
  LightPink,
  Pink,

  // Red colors
  DarkRed,
  Red,
  Firebrick,
  Crimson,
  IndianRed,
  LightCoral,
  Salmon,
  DarkSalmon,
  LightSalmon,

  // Orange colors
  OrangeRed,
  Tomato,
  DarkOrange,
  Coral,
  Orange,

  // Yellow colors
  DarkKhaki,
  Gold,
  Khaki,
  PeachPuff,
  Yellow,
  PaleGoldenrod,
  Moccasin,
  PapayaWhip,
  LightGoldenrodYellow,
  LemonChiffon,
  LightYellow,

  // Brown colors
  Maroon,
  Brown,
  SaddleBrown,
  Sienna,
  Chocolate,
  DarkGoldenrod,
  Peru,
  RosyBrown,
  Goldenrod,
  SandyBrown,
  Tan,
  Burlywood,
  Wheat,
  NavajoWhite,
  Bisque,
  BlanchedAlmond,
  Cornsilk,

  // Green colors
  DarkGreen,
  Green,
  DarkOliveGreen,
  ForestGreen,
  SeaGreen,
  Olive,
  OliveDrab,
  MediumSeaGreen,
  LimeGreen,
  Lime,
  SpringGreen,
  MediumSpringGreen,
  DarkSeaGreen,
  MediumAquamarine,
  YellowGreen,
  LawnGreen,
  Chartreuse,
  LightGreen,
  GreenYellow,
  PaleGreen,

  // Cyan colors
  Teal,
  DarkCyan,
  LightSeaGreen,
  CadetBlue,
  DarkTurquoise,
  MediumTurquoise,
  Turquoise,
  Aqua,
  Cyan,
  Aquamarine,
  PaleTurquoise,
  LightCyan,

  // Blue colors
  Navy,
  DarkBlue,
  MediumBlue,
  Blue,
  MidnightBlue,
  RoyalBlue,
  SteelBlue,
  DodgerBlue,
  DeepSkyBlue,
  CornflowerBlue,
  SkyBlue,
  LightSkyBlue,
  LightSteelBlue,
  LightBlue,
  PowderBlue,

  // Purple, violet, and magenta colors
  Indigo,
  Purple,
  DarkMagenta,
  DarkViolet,
  DarkSlateBlue,
  BlueViolet,
  DarkOrchid,
  Fuchsia,
  Magenta,
  SlateBlue,
  MediumSlateBlue,
  MediumOrchid,
  MediumPurple,
  Orchid,
  Violet,
  Plum,
  Thistle,
  Lavender,

  // White colors
  MistyRose,
  AntiqueWhite,
  Linen,
  Beige,
  WhiteSmoke,
  LavenderBlush,
  OldLace,
  AliceBlue,
  Seashell,
  GhostWhite,
  Honeydew,
  FloralWhite,
  Azure,
  MintCream,
  Snow,
  Ivory,
  White,

  // Gray and black colors
  Black,
  DarkSlateGray,
  DimGray,
  SlateGray,
  Gray,
  LightSlateGray,
  DarkGray,
  Silver,
  LightGray,
  Gainsboro,

  // None
  None,
}
