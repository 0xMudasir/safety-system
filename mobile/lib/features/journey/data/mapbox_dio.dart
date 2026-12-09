import 'package:dio/dio.dart';
import 'package:safetysystem/core/constants.dart';

/// An HTTP client for Mapbox's web APIs, separate from the backend's, so the
/// user's ID token never goes to Mapbox; each request carries the app's
/// public access token instead, as Mapbox requires.
Dio createMapboxDio() => Dio(
  BaseOptions(
    baseUrl: AppConstants.mapboxApiBaseUrl,
    connectTimeout: AppConstants.apiConnectTimeout,
    sendTimeout: AppConstants.apiTransferTimeout,
    receiveTimeout: AppConstants.apiTransferTimeout,
  ),
);
