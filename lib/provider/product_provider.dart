import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

enum FetchStatus { loading, success, error }

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  FetchStatus _status = FetchStatus.loading;
  List<ProductModel> _products = [];
  String _errorMessage = '';
  bool _isOffline = false;

  FetchStatus get status => _status;
  List<ProductModel> get products => _products;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;
  bool get sudahAdaData => _products.isNotEmpty;

  Future<void> fetchProducts() async {
    _status = FetchStatus.loading;
    _isOffline = false;
    notifyListeners();

    try {
      _products = await _apiService.getProducts();
      _status = FetchStatus.success;
    } on DioException catch (e) {
      _status = FetchStatus.error;

      if (e.type == DioExceptionType.connectionError) {
        _isOffline = true;

        if (sudahAdaData) {
          _status = FetchStatus.success;
          _errorMessage = '';
        } else {
          _errorMessage =
              'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler kamu.';
        }
      } else {
        _errorMessage = _pesanDariError(e);
      }
    } catch (e) {
      _status = FetchStatus.error;
      _errorMessage = 'Terjadi kesalahan yang tidak diketahui.';
    }

    notifyListeners();
  }

  String _pesanDariError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi terlalu lambat. Coba lagi dalam beberapa saat.';
    }

    if (e.type == DioExceptionType.badResponse) {
      final kodeStatus = e.response?.statusCode;
      if (kodeStatus == 404) return 'Data tidak ditemukan.';
      if (kodeStatus == 500) {
        return 'Server sedang bermasalah. Coba lagi nanti.';
      }
      return 'Terjadi kesalahan dari server (kode: $kodeStatus).';
    }

    return 'Gagal memuat data. Coba lagi.';
  }
}
