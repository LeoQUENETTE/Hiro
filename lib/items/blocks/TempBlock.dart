import 'package:hiro_app/items/blocks/Block.dart';
import 'package:hiro_app/items/BlockType.dart';

import '../Content.dart';

class TemporaryBlock extends Block{
  final int end_time;
  final int start_time;
  TemporaryBlock({
    required super.block_uuid,
    required super.target,
    required super.pause,
    required this.end_time,
    required this.start_time}) : super(blocktype: Blocktype.temp);

  @override
  Map<String, String> toMap() {
    return {
      ...super.toMap(),
      "time_start_block" : start_time.toString(),
      "time_end_block" : end_time.toString()
    };
  }

  factory TemporaryBlock.fromMap(Map<String, dynamic> map){
    return TemporaryBlock(
        block_uuid: map['block_uuid'],
        target: Content.fromMap(map),
        end_time: map['time_end_block'],
        start_time: map['time_start_block'],
        pause : map['pause']
    );
  }

  factory TemporaryBlock.fromBlock(Block block){
    if (block is TemporaryBlock){
      return TemporaryBlock(
          block_uuid: block.block_uuid,
          target: block.target,
          end_time: block.end_time,
          start_time: block.start_time,
          pause: block.pause
      );
    }

    return TemporaryBlock(
        block_uuid: block.block_uuid,
        target: block.target,
        pause: block.pause,
        end_time: DateTime.now().millisecondsSinceEpoch,
        start_time: DateTime.now().millisecondsSinceEpoch
    );
  }

  @override
  bool isActive() {
    return end_time > DateTime.now().millisecondsSinceEpoch && super.isActive();
  }
}