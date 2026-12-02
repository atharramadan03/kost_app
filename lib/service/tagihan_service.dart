import 'package:dio/dio.dart';
import '../helpers/api_client.dart';
import '../model/tagihan.dart';

// Endpoint tagihan berada di API 2 (baseUrlApi2)
class TagihanService {
  final ApiClient _apiClient = ApiClient(baseUrl: baseUrlApi2);

  Future<List<Tagihan>> listData() async {
    final Response response = await _apiClient.get('tagihan');
    final List data = response.data as List;
    List<Tagihan> result =
        data.map((json) => Tagihan.fromJson(json)).toList();
    return result;
  }

  Future<Tagihan> simpan(Tagihan tagihan) async {
    var data = tagihan.toJson();
    final Response response = await _apiClient.post('tagihan', data);
    Tagihan result = Tagihan.fromJson(response.data);
    return result;
  }

  Future<Tagihan> ubah(Tagihan tagihan, String id) async {
    var data = tagihan.toJson();
    final Response response = await _apiClient.put('tagihan/$id', data);
    Tagihan result = Tagihan.fromJson(response.data);
    return result;
  }

  Future<Tagihan> getById(String id) async {
    final Response response = await _apiClient.get('tagihan/$id');
    Tagihan result = Tagihan.fromJson(response.data);
    return result;
  }

  Future<Tagihan> hapus(Tagihan tagihan) async {
    final Response response =
        await _apiClient.delete('tagihan/${tagihan.id}');
    Tagihan result = Tagihan.fromJson(response.data);
    return result;
  }
}
