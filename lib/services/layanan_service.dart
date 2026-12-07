import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:isihlaundry_3008/models/layanan.dart';

/// Semua komunikasi dengan REST API ada di class ini.
/// Widget dan provider tidak memanggil http secara langsung.
///
/// API: file JSON di repositori GitHub, dibaca lewat raw.githubusercontent.com.
/// GET {baseUrl}/api/layanan.json -> { toko, durasi[], layanan[] }
class LayananService {
  LayananService({http.Client? client, String? url})
      : _client = client ?? http.Client(),
        _url = Uri.parse(url ?? defaultUrl);

  static const defaultUrl =
      'https://raw.githubusercontent.com/selaluar/2411533008_Aplikasi-mobile_Laundry/main/api/layanan.json';
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;
  final Uri _url;

  /// GET layanan.json — daftar layanan dan pilihan durasi.
  Future<Katalog> fetchKatalog() async {
    final http.Response response;
    try {
      response = await _client.get(_url).timeout(_timeout);
    } on TimeoutException {
      throw LayananServiceException(
          'Server terlalu lama menjawab. Periksa koneksi internet.');
    } on http.ClientException {
      // http membungkus error jaringan (misalnya tidak ada internet)
      throw LayananServiceException('Tidak ada koneksi internet.');
    }

    // Status 2xx berarti berhasil; selain itu dianggap error
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw LayananServiceException(
          'Server menjawab dengan status ${response.statusCode}.');
    }

    try {
      // utf8.decode: agar huruf seperti "m²" dan "–" terbaca benar
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return Katalog.fromJson(body as Map<String, dynamic>);
    } on FormatException {
      throw LayananServiceException('Format data dari server tidak dikenali.');
    } on TypeError {
      throw LayananServiceException('Format data dari server tidak dikenali.');
    }
  }

  void close() => _client.close();
}

class LayananServiceException implements Exception {
  LayananServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
