import 'package:flutter/material.dart';
import 'package:hiro_app/db/DbHelper.dart';
import 'package:hiro_app/db/Keys.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../items/blocks/Block.dart';
import '../items/Content.dart';

class SupabaseHelper  {
  static final SupabaseHelper instance = SupabaseHelper._instance();
  static final supabase = Supabase.instance.client;

  SupabaseHelper._instance();

  Future<void> init() async {
    await Supabase.initialize(
      url: SUPABASE_DB_URL,
      publishableKey: SUPABASE_PUBLISHABLE_KEY,
    );
  }

  Future<void> insertWebsite(Website web) async{
    try {
      await supabase.rpc('insert_website',params: web.toMap());
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<void> updateWebsite(Website web) async{
    try {
      await supabase.rpc('update_website',params: web.toMap());
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow; 
    }
  }

  Future<List<Website>> getAllWebsites() async {
    try {
      List<Website> websites = [];
      List<Map<String, dynamic>> res = await supabase.rpc('get_websites');
      for (int i = 0; i < res.length; i ++){
        websites.add(Website.fromMap(res[i]));
      }
      return websites;
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<Website> getWebsiteByURL(String url) async {
    try {
      List<Map<String, dynamic>> res = await supabase.rpc('get_websites_by_url',params: {'p_url' : url});
      if (res.isEmpty || res.length > 1){
        throw PostgrestException(message: "URL present more than once in the database.");
      }else{
        return Website.fromMap(res[0]);
      }
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<void> deleteWebsiteByURL(Website web) async{
    try {
      await supabase.rpc('delete_website', params:{'url' : web.url});
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<void> deleteWebsite(Website web) async{
    try {
      await supabase.rpc('delete_website', params:{'website_uuid' : web.uuid});
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow; 
    }
  }


  Future<void> deleteAllWebsite() async {
    try{
      await supabase.from('website').delete();
    }on PostgrestException catch(e){
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }


  Future<void> insertBlock(Block block) async{
    try {
      await supabase.rpc('insert_block', params: block.toMap());
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow; 
    }
  }

  Future<void> updateBlock(Block block) async{
    try {
      await supabase.rpc('update_block', params: block.toMap());
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow; 
    }
  }

  Future<List<Block>> getAllBlocks() async {
    try {
      List<Block> blocks = [];
      final res = await supabase.rpc('get_blocks', params: {'p_user_uuid' : DbHelper.user_uuid});
      for (int i = 0; i < res.length; i++){
        blocks.add(Block.fromMap(res[i]));
      }
      return blocks;
    } on PostgrestException catch(e){
      debugPrint('Erreur de récupérationd des blocks : ${e.message}');
      rethrow;
    }
  }

  Future<void> deleteBlock(Block block) async{
    try {
      await supabase.rpc('delete_block',params: {'p_block_uuid':block.block_uuid,'p_user_uuid':block.user_uuid});
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow; 
    }
  }
  Future<void> deleteAllBlock() async{
    try {
      await supabase.rpc('delete_all_block',params: {'user_uuid' : DbHelper.user_uuid});
    } on PostgrestException catch (e) {
      debugPrint('Erreur Supabase : ${e.code} - ${e.message}');
      rethrow;
    }
  }

}