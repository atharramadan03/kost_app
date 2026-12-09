import 'package:dio/dio.dart';
import '../helpers/api_client.dart';
import '../model/penghuni.dart';

// Endpoint penghuni berada di API 1 (baseUrlApi1)
class PenghuniService {
  Future<List<Penghuni>> listData() async {
    final Response response = await ApiClient().get('penghuni');
    final List data = response.data as List;
    List<Penghuni> result =
        data.map((json) => Penghuni.fromJson(json)).toList();
    return result;
  }

  Future<Penghuni> simpan(Penghuni penghuni) async {
    var data = penghuni.toJson();
    final Response response = await ApiClient().post('penghuni', data);
    Penghuni result = Penghuni.fromJson(response.data);
    return result;
  }

  Future<Penghuni> ubah(Penghuni penghuni, String id) async {
    var data = penghuni.toJson();
    final Response response = await ApiClient().put('penghuni/$id', data);
    Penghuni result = Penghuni.fromJson(response.data);
    return result;
  }

  Future<Penghuni> getById(String id) async {
    final Response response = await ApiClient().get('penghuni/$id');
    Penghuni result = Penghuni.fromJson(response.data);
    return result;
  }

  Future<Penghuni> hapus(Penghuni penghuni) async {
    final Response response =
        await ApiClient().delete('penghuni/${penghuni.id}');
    Penghuni result = Penghuni.fromJson(response.data);
    return result;
  }
}
