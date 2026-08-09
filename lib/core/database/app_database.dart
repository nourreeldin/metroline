import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Manages the local SQLite database: schema creation, migrations, and seeding.
///
/// Schema is aligned with the remote Supabase dataset structure.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static Database? _database;
  static const int _version = 2;
  static const String _dbName = 'metroline.db';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE dataset_metadata (
        version INTEGER PRIMARY KEY,
        released_at TEXT NOT NULL,
        release_notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transit_systems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name_en TEXT NOT NULL,
        name_ar TEXT NOT NULL,
        type TEXT NOT NULL DEFAULT 'Metro',
        status TEXT NOT NULL DEFAULT 'Operational'
      )
    ''');

    await db.execute('''
      CREATE TABLE lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        system_id INTEGER NOT NULL,
        name_en TEXT NOT NULL,
        name_ar TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Operational',
        total_length_km REAL,
        FOREIGN KEY(system_id) REFERENCES transit_systems(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE stations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name_en TEXT NOT NULL,
        name_ar TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        is_interchange INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE station_lines (
        station_id INTEGER NOT NULL,
        line_id INTEGER NOT NULL,
        sequence_order INTEGER NOT NULL,
        branch_name TEXT DEFAULT 'Main branch',
        PRIMARY KEY(station_id, line_id),
        FOREIGN KEY(station_id) REFERENCES stations(id),
        FOREIGN KEY(line_id) REFERENCES lines(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE fares (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        system_id INTEGER NOT NULL,
        max_stations INTEGER NOT NULL,
        price_egp REAL NOT NULL,
        FOREIGN KEY(system_id) REFERENCES transit_systems(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE segments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        from_station_id INTEGER NOT NULL,
        to_station_id INTEGER NOT NULL,
        line_id INTEGER NOT NULL,
        distance_meters INTEGER NOT NULL,
        duration_seconds INTEGER NOT NULL,
        FOREIGN KEY(from_station_id) REFERENCES stations(id),
        FOREIGN KEY(to_station_id) REFERENCES stations(id),
        FOREIGN KEY(line_id) REFERENCES lines(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE user_trips (
        id TEXT PRIMARY KEY,
        system_id INTEGER NOT NULL,
        from_station_id INTEGER NOT NULL,
        to_station_id INTEGER NOT NULL,
        from_station_name_en TEXT NOT NULL,
        from_station_name_ar TEXT NOT NULL,
        to_station_name_en TEXT NOT NULL,
        to_station_name_ar TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        transfers_count INTEGER DEFAULT 0,
        fare_egp REAL,
        lines_summary_json TEXT,
        status TEXT NOT NULL DEFAULT 'completed',
        created_at TEXT NOT NULL
      )
    ''');

    // Try to sync from Supabase, otherwise fallback to seed baseline data
    await _syncFromSupabase(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Drop all tables and recreate them to ensure fresh data
    await db.execute('DROP TABLE IF EXISTS user_trips');
    await db.execute('DROP TABLE IF EXISTS segments');
    await db.execute('DROP TABLE IF EXISTS fares');
    await db.execute('DROP TABLE IF EXISTS station_lines');
    await db.execute('DROP TABLE IF EXISTS stations');
    await db.execute('DROP TABLE IF EXISTS lines');
    await db.execute('DROP TABLE IF EXISTS transit_systems');
    await db.execute('DROP TABLE IF EXISTS dataset_metadata');
    
    await _onCreate(db, newVersion);
  }

  /// Syncs data from Supabase into local database.
  Future<void> _syncFromSupabase(Database db) async {
    try {
      final supabase = Supabase.instance.client;
      
      final systems = await supabase.from('transit_systems').select();
      final lines = await supabase.from('lines').select();
      final stationsData = await supabase.from('stations').select();
      final stations = stationsData.map((s) {
        final map = Map<String, dynamic>.from(s);
        if (map['is_interchange'] is bool) {
          map['is_interchange'] = map['is_interchange'] ? 1 : 0;
        }
        return map;
      }).toList();
      final stationLines = await supabase.from('station_lines').select();
      final segments = await supabase.from('segments').select();
      final fares = await supabase.from('fares').select();
      
      final batch = db.batch();
      
      for (final s in systems) batch.insert('transit_systems', s);
      for (final l in lines) batch.insert('lines', l);
      for (final s in stations) batch.insert('stations', s);
      for (final sl in stationLines) batch.insert('station_lines', sl);
      for (final s in segments) batch.insert('segments', s);
      for (final f in fares) batch.insert('fares', f);
      
      await batch.commit(noResult: true);
      print('[AppDatabase] Supabase sync completed successfully');
    } catch (e) {
      print('[AppDatabase] Supabase sync failed: $e, falling back to seed');
      await _seedBaseline(db);
    }
  }

  /// Seeds the database with the bundled baseline transit dataset.
  Future<void> _seedBaseline(Database db) async {
    try {
      final jsonStr =
          await rootBundle.loadString('assets/seed/baseline_transit_v1.json');
      final data = json.decode(jsonStr) as Map<String, dynamic>;

      final batch = db.batch();

      // Insert dataset metadata
      if (data['dataset_metadata'] != null) {
        batch.insert(
            'dataset_metadata', data['dataset_metadata'] as Map<String, dynamic>);
      }
      // Insert transit systems
      for (final sys in (data['transit_systems'] as List? ?? [])) {
        batch.insert('transit_systems', sys as Map<String, dynamic>);
      }
      // Insert lines
      for (final line in (data['lines'] as List? ?? [])) {
        batch.insert('lines', line as Map<String, dynamic>);
      }
      // Insert stations
      for (final station in (data['stations'] as List? ?? [])) {
        batch.insert('stations', station as Map<String, dynamic>);
      }
      // Insert station_lines
      for (final sl in (data['station_lines'] as List? ?? [])) {
        batch.insert('station_lines', sl as Map<String, dynamic>);
      }
      // Insert segments
      for (final seg in (data['segments'] as List? ?? [])) {
        batch.insert('segments', seg as Map<String, dynamic>);
      }
      // Insert fares
      for (final fare in (data['fares'] as List? ?? [])) {
        batch.insert('fares', fare as Map<String, dynamic>);
      }

      await batch.commit(noResult: true);
    } catch (e) {
      // Seed file not found or malformed — app will work with empty DB
      // ignore: avoid_print
      print('[AppDatabase] Seed failed: $e');
    }
  }

  /// Prunes user_trips older than 30 days.
  Future<void> pruneOldTrips() async {
    final db = await database;
    await db.delete(
      'user_trips',
      where: "created_at < datetime('now', '-30 days')",
    );
  }

  /// Clears all user trip history.
  Future<void> clearAllTrips() async {
    final db = await database;
    await db.delete('user_trips');
  }
}
