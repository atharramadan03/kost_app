import 'package:dio/dio.dart';
import '../helpers/api_client.dart';
import '../model/kamar.dart';

// Endpoint kamar berada di API 1 (baseUrlApi1)
class KamarService {
  Future<List<Kamar>> listData() async {
    final Response response = await ApiClient().get('kamar');
    final List data = response.data as List;
    List<Kamar> result = data.map((json) => Kamar.fromJson(json)).toList();
    return result;
  }

  Future<Kamar> simpan(Kamar kamar) async {
    var data = kamar.toJson();
    final Response response = await ApiClient().post('kamar', data);
    Kamar result = Kamar.fromJson(response.data);
    return result;
  }

  Future<Kamar> ubah(Kamar kamar, String id) async {
    var data = kamar.toJson();
    final Response response = await ApiClient().put('kamar/$id', data);
    Kamar result = Kamar.fromJson(response.data);
    return result;
  }

  Future<Kamar> getById(String id) async {
    final Response response = await ApiClient().get('kamar/$id');
    Kamar result = Kamar.fromJson(response.data);
    return result;
  }

  Future<Kamar> hapus(Kamar kamar) async {
    final Response response = await ApiClient().delete('kamar/${kamar.id}');
    Kamar result = Kamar.fromJson(response.data);
    return result;
  }
}
