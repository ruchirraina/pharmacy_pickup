import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Local Dio [HttpClientAdapter] simulating the Jaipur Pharmacy Pickup backend.
///
/// Serves fake over-the-counter product JSON, handles mock authentication, and
/// stores submitted pickup reservations in memory without any network calls.
class MockDioAdapter implements HttpClientAdapter {
  MockDioAdapter({
    this.simulatedDelay = const Duration(milliseconds: 120),
    this.simulateOffline = false,
  });

  final Duration simulatedDelay;
  bool simulateOffline;

  final List<Map<String, dynamic>> _reservations = [];
  int _nextReservationNumber = 1001;

  static final List<Map<String, dynamic>> _seedProducts = [
    {
      'id': 'otc-001',
      'name': 'Paracetamol 500 mg Tablets',
      'name_hi': 'पैरासिटामोल 500 mg टैबलेट',
      'category': 'Pain & Fever',
      'category_hi': 'दर्द व बुखार',
      'description':
          'Standard over-the-counter tablets for mild fever and everyday aches. Demo item only.',
      'description_hi':
          'हल्के बुखार और सामान्य दर्द के लिए ओवर-द-काउंटर टैबलेट। केवल डेमो उत्पाद।',
      'price_inr': 32.0,
      'pack_size': '15 tablets',
      'in_stock': true,
      'icon_name': 'medication',
    },
    {
      'id': 'otc-002',
      'name': 'Mint Antacid Relief Gel',
      'name_hi': 'पुदीना एंटासिड राहत जेल',
      'category': 'Digestive Care',
      'category_hi': 'पाचन देखभाल',
      'description':
          'Cooling peppermint-flavoured oral suspension for occasional acidity and heartburn.',
      'description_hi':
          'सामान्य एसिडिटी और सीने की जलन से राहत के लिए पुदीना फ्लेवर जेल।',
      'price_inr': 115.0,
      'pack_size': '170 ml bottle',
      'in_stock': true,
      'icon_name': 'local_drink',
    },
    {
      'id': 'otc-003',
      'name': 'Waterproof Adhesive Bandages',
      'name_hi': 'वाटरप्रूफ चिपकने वाली पट्टियाँ',
      'category': 'First Aid',
      'category_hi': 'प्राथमिक चिकित्सा',
      'description':
          'Flexible assorted wash-proof strips for minor cuts, scrapes, and blisters.',
      'description_hi':
          'छोटे कट, खरोंच और छालों के लिए लचीली वाटरप्रूफ पट्टियों का पैक।',
      'price_inr': 65.0,
      'pack_size': '20 strips',
      'in_stock': true,
      'icon_name': 'healing',
    },
    {
      'id': 'otc-004',
      'name': 'Vitamin C + Zinc Chewables',
      'name_hi': 'विटामिन C + जिंक चबाने वाली गोली',
      'category': 'Daily Wellness',
      'category_hi': 'दैनिक स्वास्थ्य',
      'description':
          'Tangy orange chewable tablets supporting everyday nutrition and wellness.',
      'description_hi':
          'दैनिक पोषण और स्वास्थ्य के लिए संतरे के स्वाद वाली चबाने योग्य गोलियाँ।',
      'price_inr': 145.0,
      'pack_size': '30 tablets',
      'in_stock': true,
      'icon_name': 'wb_sunny',
    },
    {
      'id': 'otc-005',
      'name': 'Lemon Fresh Hand Sanitiser',
      'name_hi': 'नींबू फ्रेश हैंड सैनिटाइज़र',
      'category': 'Hygiene',
      'category_hi': 'स्वच्छता',
      'description':
          'Quick-drying pocket gel with citrus fragrance and aloe moisturisers.',
      'description_hi':
          'नींबू की खुशबू और एलोवेरा नमी के साथ तुरंत सूखने वाला पॉकेट जेल।',
      'price_inr': 85.0,
      'pack_size': '100 ml flip-cap',
      'in_stock': true,
      'icon_name': 'clean_hands',
    },
    {
      'id': 'otc-006',
      'name': 'Oral Rehydration Salts (ORS)',
      'name_hi': 'ओआरएस इलेक्ट्रोलाइट पैक',
      'category': 'Hydration',
      'category_hi': 'हाइड्रेशन',
      'description':
          'Ready-to-mix electrolyte sachets ideal for Jaipur summer hydration.',
      'description_hi':
          'जयपुर की गर्मी में तुरंत ताज़गी और हाइड्रेशन के लिए इलेक्ट्रोलाइट सैशे।',
      'price_inr': 42.0,
      'pack_size': '2 x 21 g sachets',
      'in_stock': true,
      'icon_name': 'water_drop',
    },
    {
      'id': 'otc-007',
      'name': 'Antiseptic First-Aid Cream',
      'name_hi': 'एंटीसेप्टिक फर्स्ट-एड क्रीम',
      'category': 'First Aid',
      'category_hi': 'प्राथमिक चिकित्सा',
      'description':
          'Gentle soothing cream for minor skin grazes and household nicks.',
      'description_hi':
          'हल्की खरोंच और छोटी त्वचा चोट के लिए सौम्य एंटीसेप्टिक क्रीम।',
      'price_inr': 78.0,
      'pack_size': '30 g tube',
      'in_stock': true,
      'icon_name': 'medical_services',
    },
    {
      'id': 'otc-008',
      'name': 'Tulsi Honey Throat Lozenges',
      'name_hi': 'तुलसी शहद गले की गोलियाँ',
      'category': 'Throat Care',
      'category_hi': 'गले की देखभाल',
      'description':
          'Soothing herbal lozenges made with tulsi and honey extracts.',
      'description_hi':
          'तुलसी और शहद के अर्क से बनी गले को आराम देने वाली हर्बल गोलियाँ।',
      'price_inr': 55.0,
      'pack_size': '12 lozenges',
      'in_stock': true,
      'icon_name': 'eco',
    },
    {
      'id': 'otc-009',
      'name': 'Digital Fever Thermometer',
      'name_hi': 'डिजिटल बुखार थर्मामीटर',
      'category': 'Home Devices',
      'category_hi': 'घरेलू उपकरण',
      'description':
          'Compact Celsius/Fahrenheit digital thermometer with beep alert and protective case.',
      'description_hi':
          'बीप अलर्ट और सुरक्षा केस के साथ कॉम्पैक्ट डिजिटल थर्मामीटर।',
      'price_inr': 240.0,
      'pack_size': '1 unit',
      'in_stock': true,
      'icon_name': 'thermostat',
    },
    {
      'id': 'otc-010',
      'name': 'Herbal Pain Relief Balm',
      'name_hi': 'हर्बल दर्द निवारक बाम',
      'category': 'Pain & Fever',
      'category_hi': 'दर्द व बुखार',
      'description':
          'Traditional eucalyptus and wintergreen balm for tired muscles and forehead.',
      'description_hi':
          'थकी मांसपेशियों और सिरदर्द के लिए नीलगिरी व विंटरग्रीन हर्बल बाम।',
      'price_inr': 95.0,
      'pack_size': '25 g jar',
      'in_stock': true,
      'icon_name': 'spa',
    },
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (simulateOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Simulated offline mode',
      );
    }

    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/api/v1/products') {
      return _jsonResponse(200, {'products': _seedProducts});
    }

    if (method == 'POST' && path == '/api/v1/auth/login') {
      final data = _asMap(options.data);
      final email = (data['email'] as String? ?? '').trim();
      final password = data['password'] as String? ?? '';

      if (!email.contains('@') || password.length < 6) {
        return _jsonResponse(400, {
          'message': 'Enter a valid email and a password of 6+ characters.',
        });
      }

      final rawName = email.split('@').first;
      final displayName = rawName.isEmpty
          ? 'Jaipur Customer'
          : '${rawName[0].toUpperCase()}${rawName.substring(1)}';

      return _jsonResponse(200, {
        'email': email,
        'token': 'mock-token-${DateTime.now().millisecondsSinceEpoch}',
        'display_name': displayName,
        'signed_at': DateTime.now().toIso8601String(),
      });
    }

    if (method == 'GET' && path == '/api/v1/reservations') {
      return _jsonResponse(200, {
        'reservations': List<Map<String, dynamic>>.from(_reservations.reversed),
      });
    }

    if (method == 'POST' && path == '/api/v1/reservations') {
      final data = _asMap(options.data);
      final customerName = (data['customer_name'] as String? ?? '').trim();
      final phoneNumber = (data['phone_number'] as String? ?? '').trim();
      final items = data['items'] as List<dynamic>? ?? const [];

      if (customerName.isEmpty || phoneNumber.isEmpty || items.isEmpty) {
        return _jsonResponse(400, {
          'message': 'Name, phone number, and at least one item are required.',
        });
      }

      final id = 'JPR-${_nextReservationNumber++}';
      final created = <String, dynamic>{
        'id': id,
        'customer_name': customerName,
        'phone_number': phoneNumber,
        'pickup_date_time': data['pickup_date_time'],
        'items': items,
        'total_inr': data['total_inr'],
        'status': 'confirmed',
        'created_at': DateTime.now().toIso8601String(),
      };
      _reservations.add(created);
      return _jsonResponse(201, {'reservation': created});
    }

    return _jsonResponse(404, {'message': 'Route not found: $method $path'});
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return const {};
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
