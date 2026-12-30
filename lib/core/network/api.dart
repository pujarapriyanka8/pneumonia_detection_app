import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ResearchApi {
  ResearchApi(String baseUrl, {http.Client? client})
      : base = Uri.parse(baseUrl.trim().replaceAll(RegExp(r'/+$'), '')),
        client = client ?? http.Client() {
    if (!['http', 'https'].contains(base.scheme) || base.host.isEmpty ||
        base.hasQuery || base.hasFragment || base.userInfo.isNotEmpty) {
      throw const FormatException('Enter a server URL such as http://10.0.2.2:8000');
    }
  }
  final Uri base;
  final http.Client client;
  Uri endpoint(String path) => Uri.parse('$base/$path');
  void close() => client.close();

  Map<String, dynamic> decode(http.Response response) {
    dynamic payload;
    try { payload = jsonDecode(utf8.decode(response.bodyBytes)); }
    catch (_) { throw Exception('The server returned an unreadable response (${response.statusCode}).'); }
    if (response.statusCode != 200) {
      final detail = payload is Map ? payload['detail'] : null;
      throw Exception(detail is String ? detail : 'Request failed (${response.statusCode}). Check the input and server.');
    }
    if (payload is! Map<String, dynamic>) {
      throw Exception('Unexpected server response.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> health() async => decode(
      await client.get(endpoint('health')).timeout(const Duration(seconds: 15)));

  Future<Map<String, dynamic>> predict({
    required Uint8List bytes, required String filename, required String model,
    double? age, String? sex, required bool gradcam, required bool shap,
  }) async {
    final request = http.MultipartRequest('POST', endpoint('predict'));
    request.fields.addAll({'model_name': model,
      'include_gradcam': '$gradcam', 'include_shap': '$shap'});
    if (age != null) request.fields['age'] = '$age';
    if (sex != null) request.fields['sex'] = sex;
    request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
    final response = await (() async {
      final stream = await client.send(request);
      return http.Response.fromStream(stream);
    })().timeout(const Duration(minutes: 5));
    return decode(response);
  }
}

String? validatePreparedPng(Uint8List bytes) {
  if (bytes.length > 8 * 1024 * 1024) return 'Choose an image smaller than 8 MB.';
  const signature = [137, 80, 78, 71, 13, 10, 26, 10];
  if (bytes.length < 24) return 'Choose a prepared PNG image.';
  for (var i = 0; i < signature.length; i++) {
    if (bytes[i] != signature[i]) return 'Choose a prepared PNG image.';
  }
  final data = ByteData.sublistView(bytes);
  if (data.getUint32(16) != 224 || data.getUint32(20) != 224) {
    return 'Use a prepared 224 × 224 dataset PNG; camera photos and DICOM are unsupported.';
  }
  return null;
}
