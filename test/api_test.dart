import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rsna_research_app/core/network/api.dart';

void main() {
  test('non HTTP server URLs rejected', () {
    expect(() => ResearchApi('file:///private'), throwsFormatException);
  });
  test('PNG dimensions and signature checked', () {
    expect(validatePreparedPng(Uint8List(24)), isNotNull);
    final bytes = Uint8List(24);
    bytes.setRange(0, 8, [137, 80, 78, 71, 13, 10, 26, 10]);
    ByteData.sublistView(bytes)..setUint32(16, 224)..setUint32(20, 224);
    expect(validatePreparedPng(bytes), isNull);
    ByteData.sublistView(bytes).setUint32(16, 1024);
    expect(validatePreparedPng(bytes), isNotNull);
  });
  test('health uses configured URL', () async {
    final api = ResearchApi('http://localhost:8000/', client: MockClient((request) async {
      expect(request.url.toString(), 'http://localhost:8000/health');
      return http.Response('{"status":"running"}', 200);
    }));
    expect((await api.health())['status'], 'running');
    api.close();
  });
  test('API error is displayed as readable text', () {
    final api = ResearchApi('http://localhost:8000');
    expect(() => api.decode(http.Response('{"detail":"Use prepared PNG"}', 422)), throwsException);
    api.close();
  });
}
