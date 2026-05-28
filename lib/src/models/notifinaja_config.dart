class NotifinajaConfig {
  const NotifinajaConfig({
    required this.apiKey,
    required this.baseUrl,
  });

  final String apiKey;
  final String baseUrl;

  Uri resolve(String path) {
    final normalizedBaseUrl = baseUrl.endsWith("/")
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith("/") ? path : "/$path";

    return Uri.parse("$normalizedBaseUrl$normalizedPath");
  }
}
