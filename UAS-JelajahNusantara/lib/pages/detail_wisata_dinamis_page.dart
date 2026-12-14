import 'package:flutter/material.dart';

import '../services/opentripmap_service.dart';

class DetailWisataDinamisPage extends StatefulWidget {
  final String xid;

  const DetailWisataDinamisPage({
    super.key,
    required this.xid,
  });

  @override
  State<DetailWisataDinamisPage> createState() =>
      _DetailWisataDinamisPageState();
}

class _DetailWisataDinamisPageState
    extends State<DetailWisataDinamisPage> {
  final OpenTripMapService _service = OpenTripMapService();

  Map<String, dynamic>? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  static const hijau = Color(0xFF176B52);
  static const hijauMuda = Color(0xFFE8F5EE);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.getPlaceDetails(widget.xid);

      if (!mounted) return;

      setState(() {
        _detail = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _getText(dynamic value, [String fallback = 'Informasi belum tersedia']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text('Detail Wisata'),
        backgroundColor: hijau,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildError()
              : _buildDetail(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadDetail,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetail() {
    final detail = _detail!;

    final name = _getText(detail['name']);
    final kinds = _getText(detail['kinds'], 'Destinasi wisata');

    final point = detail['point'] as Map<String, dynamic>?;

    final latitude = point?['lat'];
    final longitude = point?['lon'];

    final address = detail['address'] as Map<String, dynamic>?;

    final addressText = address == null
        ? 'Alamat belum tersedia'
        : address.entries
            .where((entry) =>
                entry.value != null &&
                entry.value.toString().trim().isNotEmpty)
            .map((entry) => entry.value.toString())
            .join(', ');

    final wikipedia = detail['wikipedia']?.toString();
    final description = detail['wikipedia_extracts']
        is Map<String, dynamic>
        ? detail['wikipedia_extracts']['text']?.toString()
        : null;

    final image = detail['preview'] is Map<String, dynamic>
        ? detail['preview']['source']?.toString()
        : null;

    final hasImage = image != null && image.isNotEmpty;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage)
            Image.network(
              image,
              width: double.infinity,
              height: 240,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  _imagePlaceholder(),
            )
          else
            _imagePlaceholder(),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: hijauMuda,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    kinds.replaceAll(',', ' • '),
                    style: const TextStyle(
                      color: hijau,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                _infoCard(
                  Icons.location_on_outlined,
                  'Alamat Destinasi',
                  addressText,
                ),

                const SizedBox(height: 14),

                _infoCard(
                  Icons.description_outlined,
                  'Tentang Destinasi',
                  _getText(description),
                ),

                const SizedBox(height: 14),

                _infoCard(
                  Icons.map_outlined,
                  'Koordinat Lokasi',
                  latitude != null && longitude != null
                      ? 'Latitude: $latitude\nLongitude: $longitude'
                      : 'Koordinat belum tersedia',
                ),

                if (wikipedia != null &&
                    wikipedia.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _infoCard(
                    Icons.language,
                    'Referensi Informasi',
                    wikipedia,
                  ),
                ],

                const SizedBox(height: 20),

                const Text(
                  'Sumber Data',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Informasi destinasi diperoleh secara dinamis '
                  'melalui OpenTripMap. Ketersediaan informasi '
                  'bergantung pada data masing-masing destinasi.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 240,
      color: hijauMuda,
      child: const Icon(
        Icons.landscape,
        size: 85,
        color: hijau,
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String title,
    String content,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: hijau),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}
