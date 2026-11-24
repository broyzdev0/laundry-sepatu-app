import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class WaHelper {
  static String getNamaTokoFromLogin() {
    final email = Supabase.instance.client.auth.currentUser?.email;
    if (email == null || !email.contains('@')) {
      return 'SoleCare';
    }

    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) {
      return 'SoleCare';
    }

    final cleaned = prefix
        .replaceAll(RegExp(r'[._\-]+'), ' & ')
        .replaceAll('&', ' & ');
    final words = cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);

    return words.map((w) {
      if (w == '&') return '&';
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
  }

  static Future<void> kirimPesanWa({
    required BuildContext context,
    required String noWa,
    required String pesan,
  }) async {
    if (noWa.trim().isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor WhatsApp customer tidak ditemukan!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String formattedNoWa = noWa.replaceAll(RegExp(r'\D'), '');
    if (formattedNoWa.startsWith('0')) {
      formattedNoWa = '62${formattedNoWa.substring(1)}';
    } else if (!formattedNoWa.startsWith('62')) {
      formattedNoWa = '62$formattedNoWa';
    }

    final String encodedPesan = Uri.encodeComponent(pesan);
    final Uri waUrl = Uri.parse('https://wa.me/$formattedNoWa?text=$encodedPesan');

    try {
      final bool launched = await launchUrl(
        waUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!context.mounted) return;

      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka WhatsApp. Pastikan aplikasi WA terinstal.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error membuka WhatsApp: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}