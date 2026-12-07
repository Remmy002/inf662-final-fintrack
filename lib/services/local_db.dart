import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaccion.dart';

/// SQLite local: sesión (token) y favoritos disponibles sin conexión.
class LocalDb {
  LocalDb._();

  static final LocalDb instancia = LocalDb._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _abrir();
    return _db!;
  }

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), 'fintrack_local.db');
    return openDatabase(
      ruta,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE ajustes(clave TEXT PRIMARY KEY, valor TEXT NOT NULL)',
        );
        await db.execute('''
          CREATE TABLE favoritos(
            usuario_id INTEGER NOT NULL,
            id INTEGER NOT NULL,
            amount REAL NOT NULL,
            description TEXT NOT NULL,
            transaction_date TEXT NOT NULL,
            categoria_id INTEGER NOT NULL,
            categoria_nombre TEXT NOT NULL,
            categoria_tipo TEXT NOT NULL,
            PRIMARY KEY (usuario_id, id)
          )
        ''');
      },
    );
  }

  // ---------- Ajustes (sesión) ----------
  Future<void> guardarAjuste(String clave, String valor) async {
    final db = await database;
    await db.insert('ajustes', {
      'clave': clave,
      'valor': valor,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> leerAjuste(String clave) async {
    final db = await database;
    final filas = await db.query(
      'ajustes',
      where: 'clave = ?',
      whereArgs: [clave],
    );
    if (filas.isEmpty) return null;
    return filas.first['valor'] as String;
  }

  Future<void> borrarAjuste(String clave) async {
    final db = await database;
    await db.delete('ajustes', where: 'clave = ?', whereArgs: [clave]);
  }

  // ---------- Favoritos ----------
  Future<List<Transaccion>> listarFavoritos(int usuarioId) async {
    final db = await database;
    final filas = await db.query(
      'favoritos',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'transaction_date DESC, id DESC',
    );
    return filas.map(Transaccion.fromMap).toList();
  }

  Future<void> guardarFavorito(int usuarioId, Transaccion transaccion) async {
    final db = await database;
    await db.insert('favoritos', {
      'usuario_id': usuarioId,
      ...transaccion.toMap(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> quitarFavorito(int usuarioId, int id) async {
    final db = await database;
    await db.delete(
      'favoritos',
      where: 'usuario_id = ? AND id = ?',
      whereArgs: [usuarioId, id],
    );
  }

  Future<void> quitarFavoritosDeCategoria(
    int usuarioId,
    int categoriaId,
  ) async {
    final db = await database;
    await db.delete(
      'favoritos',
      where: 'usuario_id = ? AND categoria_id = ?',
      whereArgs: [usuarioId, categoriaId],
    );
  }
}
