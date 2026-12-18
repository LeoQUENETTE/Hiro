import 'package:hiro_app/db/DbHelper.dart';
import 'package:hiro_app/items/BlockType.dart';
import 'package:hiro_app/items/blocks/PriorityBlock.dart';
import 'package:hiro_app/items/blocks/TempBlock.dart';
import 'package:hiro_app/items/blocks/TotalBlock.dart';

import '../../db/LanguageHandler.dart';
import '../Content.dart';

const List<String> BLOCK_TYPE_STRING_LIST = [
  'Total',
  'Temporary',
  'Priority'
];

abstract class Block{
  final Content target;
  final Blocktype blocktype;
  final String block_uuid;
  final user_uuid = DbHelper.user_uuid;
  bool pause;

  Block({required this.target, required this.blocktype, required this.block_uuid,required this.pause});

  Map<String, String> toMap(){
    return {'block_uuid' : block_uuid, 'pause' : pause.toString(),'user_uuid' : user_uuid,'uuid_target' : target.uuid, 'block_type_id' : blocktype.position.toString()};
  }
  @override
  String toString(){
    return 'Block UUID : $block_uuid | User UUID : $user_uuid | Target : ${target.getName()} | Block Type ID : ${blocktype.label}';
  }

  String getName(){
    return LanguageHandler.instance.getBlockTypeName(blocktype);
  }

  factory Block.fromMap(Map<String, dynamic> map) {
    switch (intToBlockType(map['block_type_id'])) {
      case Blocktype.total:
        return TotalBlock.fromMap(map);
      case Blocktype.temp:
        return TemporaryBlock.fromMap(map);
      case Blocktype.priority:
        return PriorityBlock.fromMap(map);
      }
  }


  bool isActive(){
    return true;
  }
}



