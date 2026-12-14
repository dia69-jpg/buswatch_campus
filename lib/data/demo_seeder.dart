import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

class DemoSeeder {
  static Future<void> seedIfEmpty() async {
    final db = await DbHelper.instance.database;

    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM bus_lines'),
    );

    if (count != null && count > 0) {
      return;
    }

    // --- LIGNE 1: Gare Centre-Ville <-> EST Nador ---
    final line1Id = await db.insert('bus_lines', {
      'code': 'L1',
      'name': 'Gare Centre-Ville - EST Nador',
      'color_hex': '#1565C0',
    });

    await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'Gare Centre-Ville',
      'stop_order': 1,
      'mins_from_prev': 0,
    });
    final l1Stop2 = await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'Place de la Libération',
      'stop_order': 2,
      'mins_from_prev': 5,
    });
    await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'Boulevard Mohammed V',
      'stop_order': 3,
      'mins_from_prev': 6,
    });
    await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'Carrefour Selouane',
      'stop_order': 4,
      'mins_from_prev': 8,
    });
    await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'Cité Universitaire',
      'stop_order': 5,
      'mins_from_prev': 4,
    });
    await db.insert('bus_stops', {
      'line_id': line1Id,
      'name': 'EST Nador (Campus)',
      'stop_order': 6,
      'mins_from_prev': 3,
    });

    // --- LIGNE 2: Hay Al Matar <-> Campus Selouane ---
    final line2Id = await db.insert('bus_lines', {
      'code': 'L2',
      'name': 'Hay Al Matar - Campus Selouane',
      'color_hex': '#2E7D32',
    });

    await db.insert('bus_stops', {
      'line_id': line2Id,
      'name': 'Hay Al Matar',
      'stop_order': 1,
      'mins_from_prev': 0,
    });
    final l2Stop2 = await db.insert('bus_stops', {
      'line_id': line2Id,
      'name': 'Hôpital Hassani',
      'stop_order': 2,
      'mins_from_prev': 7,
    });
    await db.insert('bus_stops', {
      'line_id': line2Id,
      'name': 'Marché Central',
      'stop_order': 3,
      'mins_from_prev': 5,
    });
    await db.insert('bus_stops', {
      'line_id': line2Id,
      'name': 'Route de Selouane',
      'stop_order': 4,
      'mins_from_prev': 9,
    });
    await db.insert('bus_stops', {
      'line_id': line2Id,
      'name': 'Faculté Pluridisciplinaire (FPN)',
      'stop_order': 5,
      'mins_from_prev': 5,
    });

    // --- LIGNE 3: Beni Ansar <-> EST Nador ---
    final line3Id = await db.insert('bus_lines', {
      'code': 'L3',
      'name': 'Beni Ansar - EST Nador',
      'color_hex': '#EF6C00',
    });

    await db.insert('bus_stops', {
      'line_id': line3Id,
      'name': 'Beni Ansar Port',
      'stop_order': 1,
      'mins_from_prev': 0,
    });
    await db.insert('bus_stops', {
      'line_id': line3Id,
      'name': 'Taouima',
      'stop_order': 2,
      'mins_from_prev': 10,
    });
    final l3Stop3 = await db.insert('bus_stops', {
      'line_id': line3Id,
      'name': 'Nador Al Jadid',
      'stop_order': 3,
      'mins_from_prev': 6,
    });
    await db.insert('bus_stops', {
      'line_id': line3Id,
      'name': 'Oulad Mimoun',
      'stop_order': 4,
      'mins_from_prev': 7,
    });
    await db.insert('bus_stops', {
      'line_id': line3Id,
      'name': 'EST Nador (Campus)',
      'stop_order': 5,
      'mins_from_prev': 8,
    });

    // --- LIGNE 4: Zeghanghane <-> Campus Universitaire ---
    final line4Id = await db.insert('bus_lines', {
      'code': 'L4',
      'name': 'Zeghanghane - Campus Universitaire',
      'color_hex': '#6A1B9A',
    });

    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'Centre Zeghanghane',
      'stop_order': 1,
      'mins_from_prev': 0,
    });
    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'Jaadar',
      'stop_order': 2,
      'mins_from_prev': 6,
    });
    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'Oulad Brahim',
      'stop_order': 3,
      'mins_from_prev': 5,
    });
    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'Gare Routière Nador',
      'stop_order': 4,
      'mins_from_prev': 6,
    });
    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'Cité Universitaire',
      'stop_order': 5,
      'mins_from_prev': 7,
    });
    await db.insert('bus_stops', {
      'line_id': line4Id,
      'name': 'EST Nador (Campus)',
      'stop_order': 6,
      'mins_from_prev': 3,
    });

    // --- Signalements (Reports) initiaux pour la démo ---
    final now = DateTime.now();
    await db.insert('reports', {
      'line_id': line1Id,
      'stop_id': l1Stop2,
      'status': 'PASSAGE',
      'crowd_level': 2,
      'created_at': now.subtract(const Duration(minutes: 4)).toIso8601String(),
    });
    await db.insert('reports', {
      'line_id': line2Id,
      'stop_id': l2Stop2,
      'status': 'RETARD',
      'crowd_level': 3,
      'created_at': now.subtract(const Duration(minutes: 8)).toIso8601String(),
    });
    await db.insert('reports', {
      'line_id': line3Id,
      'stop_id': l3Stop3,
      'status': 'PASSAGE',
      'crowd_level': 1,
      'created_at': now.subtract(const Duration(minutes: 2)).toIso8601String(),
    });
  }
}