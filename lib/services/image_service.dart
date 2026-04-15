

class ImageService {
  static const String baseUrl = "https://dummyjson.com/image";

  /// GENERATE IMAGE URL (MAIN FUNCTION)
  static String generateImage({
    required int width,
    required int height,
    String? text,
    String? bgColor,
    String? textColor,
    String? format,
    String? fontFamily,
    int? fontSize,
  }) {
    String url = "$baseUrl/${width}x$height";

    /// COLORS
    if (bgColor != null && textColor != null) {
      url += "/$bgColor/$textColor";
    } else if (bgColor != null) {
      url += "/$bgColor";
    }

    /// QUERY PARAMS
    Map<String, String> params = {};

    if (text != null && text.isNotEmpty) {
      params["text"] = text.replaceAll(" ", "+");
    }

    if (format != null) {
      params["type"] = format;
    }

    if (fontFamily != null) {
      params["fontFamily"] = fontFamily;
    }

    if (fontSize != null) {
      params["fontSize"] = fontSize.toString();
    }

    if (params.isNotEmpty) {
      url += "?${Uri(queryParameters: params).query}";
    }

    return url;
  }

  /// IDENTICON
  static String generateIdenticon(String hash, int size) {
    return "https://dummyjson.com/icon/$hash/$size";
  }
}