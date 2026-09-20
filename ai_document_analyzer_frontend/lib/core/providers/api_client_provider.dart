import 'package:ai_document_analyzer/core/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Single shared ApiClient for the whole app - holds the Dio instance
/// and the current access token via its interceptor. Every feature's
/// service provider depends on this one.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());