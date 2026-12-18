import 'package:flutter/cupertino.dart';
import 'package:hiro_app/items/Content.dart';
import 'package:hiro_app/items/DisplayMode.dart';
import 'package:hiro_app/items/blocks/Block.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/items/blocks/TotalBlock.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'SupabaseHelper.dart';

enum InsertResult { ok, duplicate, error }

class DbHelper {
  static final DbHelper instance = DbHelper._instance();
  static Database? _database;
  static const String _userUuidKey = 'user_uuid_key';
  static String user_uuid = '';

  DbHelper._instance();

  Future<Database> get db async {
    _database ??= await initDb();
    await SupabaseHelper.instance.init();
    if (user_uuid.isEmpty){ user_uuid = await getOrSetUserUuid(); }
    return _database!;
  }
  Future<Database> initDb() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'hiro.db');
    _database = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _database!;
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE block (
      block_uuid TEXT PRIMARY KEY,
      user_uuid TEXT,
      uuid_target TEXT ,
      block_type_id INTEGER ,
      pause BOOLEAN,
      total_block BOOLEAN,
      time_start_block INTEGER,
      time_end_block INTEGER,
      repeated_days TEXT,
      hour_start_block TEXT,
      hour_end_block TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE application (
      application_uuid TEXT PRIMARY KEY,
      name TEXT UNIQUE,
      logo_path TEXT,
      daily_consumption_minutes INTEGER,
      weekly_consumption_minutes INTEGER
    )
  ''');
  }

  Future<String> getOrSetUserUuid() async {
    final prefs = await SharedPreferences.getInstance();

    try{
      final existing = prefs.getString(_userUuidKey);
      if (existing != null && existing.isNotEmpty) {
        return existing;
      }

      final newUuid = const Uuid().v4();
      await prefs.setString(_userUuidKey, newUuid);
      return newUuid;
    }catch (error){
      return 'error';
    }
  }

  Future<InsertResult> insertBlock(Block block) async {
    final db = await instance.db;
    try {
      await db.insert('block', block.toMap());
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return InsertResult.duplicate;
      return InsertResult.error;
    }

    try {
      await SupabaseHelper.instance.insertBlock(block);
      return InsertResult.ok;
    } on PostgrestException catch (e) {
      return e.code == '23505' ? InsertResult.duplicate : InsertResult.error;
    } catch (_) {
      return InsertResult.error;
    }
  }

  Future<InsertResult> updateBlock(Block block) async { //TODO rajouter la gestion des duplicats
    Database db = await instance.db;
    try{
      await SupabaseHelper.instance.updateBlock(block);
      await db.update(
        'block',
        block.toMap(),
        where: 'block_uuid = ?',
        whereArgs: [block.block_uuid]
      );
      return InsertResult.ok;
    }on DatabaseException catch(e) {
      rethrow;
      return InsertResult.error;
    }
  }

  Future<List<Block>> selectAllBlocks() async{
    List<Block> blocks = [];
    const String req = '''
    SELECT * FROM block 
    JOIN application ON block.uuid_target = application.application_uuid
    ''';

    Database db =  (DbHelper._database == null) ? await instance.db : DbHelper._database!;
    List<Map<String, dynamic>> res = await db.rawQuery(req);
    for (int i = 0; i < res.length; i ++){
      blocks.add(Block.fromMap(res[i]));
    }

    List<Block> res2 = await SupabaseHelper.instance.getAllBlocks();
    for (int i = 0; i < res2.length; i++){
      blocks.add(res2[i]);
    }
    return blocks;
  }
  
  Future<InsertResult> deleteBlock(Block block) async {
    Database db = await instance.db;
    try {
      await SupabaseHelper.instance.deleteBlock(block);
      await db.delete('block',where: 'block_uuid = ?', whereArgs: [block.block_uuid]);
      return InsertResult.ok;
    } catch (error) {
      debugPrint(error.toString());
      return InsertResult.error;
    }
  }

  Future<int> deleteAllBlocks() async {
    Database db = await instance.db;
    try{
      await SupabaseHelper.instance.deleteAllBlock();
      return await db.rawDelete('DELETE FROM block');
    }on DatabaseException {
      return -1;
    }
  }

  Future<InsertResult> insertWebsite(Website website) async {
    try {
      await SupabaseHelper.instance.insertWebsite(website);
      return InsertResult.ok;
    } on PostgrestException catch (e) {
      return e.code == '23505' ? InsertResult.duplicate : InsertResult.error;
    } catch (_) {
      return InsertResult.error;
    }
  }

  Future<InsertResult> updateWebsite(Website website) async {
    try {
      await SupabaseHelper.instance.updateWebsite(website);
      return InsertResult.ok;
    } catch (_){
      return InsertResult.error;
    }
  }

  Future<List<Website>> getAllWebsite() async {
    try{
      return await SupabaseHelper.instance.getAllWebsites();
    }catch (_){
      rethrow;
    }
  }

  Future<Website> getWebsiteByURL(String url) async {
    try {
      final website = await SupabaseHelper.instance.getWebsiteByURL(url);
      return website;
    } catch (_) {
      rethrow;
    }
  }

  Future<InsertResult> deleteAllWebsites() async {
    try{
      await SupabaseHelper.instance.deleteAllWebsite();
      return InsertResult.ok;
    }on PostgrestException {
      return InsertResult.error;
    }
  }

  //TODO Rajouter la gestion du stockage des applications bloquées



}