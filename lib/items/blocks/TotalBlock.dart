import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/items/BlockType.dart';

import 'Block.dart';
import '../Content.dart';

class TotalBlock extends Block {
  final bool total_block;
  static final  String name = 'Total';
  TotalBlock({
    required super.block_uuid,
    required this.total_block,
    required super.target,
    required super.pause}) :
        super(blocktype: Blocktype.total);

  @override
  Map<String, String> toMap() {
    return {
      ...super.toMap(),
      "total_block" : total_block.toString()};
  }

  factory TotalBlock.fromMap(Map<String, dynamic> map){
    return TotalBlock(
        block_uuid: map['block_uuid'],
        target: Content.fromMap(map),
        total_block: map['total_block'],
        pause : map['pause']
    );
  }

  factory TotalBlock.fromBlock(Block block){
    return TotalBlock(
        block_uuid: block.block_uuid,
        target: block.target,
        total_block: true,
        pause: false
    );
  }

  @override
  String toString() {
    String blockStringValue = "OFF";
    if (total_block){blockStringValue = 'ON';}
    return "${super.toString()} | Block : $blockStringValue";
  }

  @override
  bool isActive() {
    return total_block && super.isActive();
  }
  

}