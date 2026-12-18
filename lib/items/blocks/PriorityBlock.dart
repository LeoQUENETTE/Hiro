import 'package:flutter/material.dart';
import
'package:hiro_app/items/BlockType.dart';
import 'Block.dart';
import '../Content.dart';
import '../Days.dart';

class PriorityBlock extends Block{
  final Map<Day, bool> repeated_days;
  final TimeOfDay start_time;
  final TimeOfDay end_time;
  PriorityBlock({
    required super.target,
    required super.block_uuid,
    required super.pause,
    required this.repeated_days,
    required this.start_time,
    required this.end_time
  }) : super(blocktype: Blocktype.priority);

  factory PriorityBlock.fromMap(Map<String,dynamic> map){
    List<String> daysID = map['repeated_days'].toString().split("|");
    Map<Day, bool> repeated_days_temp = {
      Day.monday : false,
      Day.tuesday : false,
      Day.wednesday : false,
      Day.thursday : false,
      Day.friday : false,
      Day.saturday : false,
      Day.sunday : false,
    };
    for (var value in daysID) {
      Day day = getAllDays()[int.parse(value)];
      repeated_days_temp[day] = true;
    }

    List<String> s_time_hour_minutes = map['hour_start_block'].split(':');
    List<String> e_time_hour_minutes = map['hour_end_block'].split(':');


    return PriorityBlock(
        target: Content.fromMap(map),
        block_uuid: map['block_uuid'],
        pause : map['pause'],
        repeated_days: repeated_days_temp,
        start_time: TimeOfDay(hour: int.parse(s_time_hour_minutes[0]), minute: int.parse(s_time_hour_minutes[1])),
        end_time: TimeOfDay(hour: int.parse(e_time_hour_minutes[0]), minute: int.parse(e_time_hour_minutes[1])),
    );
  }

  factory PriorityBlock.fromBlock(Block block){
    if (block is PriorityBlock){
      return PriorityBlock(
        end_time: block.end_time,
        target: block.target,
        pause : block.pause,
        block_uuid: block.block_uuid,
        repeated_days: block.repeated_days,
        start_time: block.start_time
      );
    }

    return PriorityBlock(
        target: block.target,
        block_uuid: block.block_uuid,
        pause : block.pause,
        repeated_days: {
          Day.monday : false,
          Day.tuesday : false,
          Day.wednesday : false,
          Day.thursday : false,
          Day.friday : false,
          Day.saturday : false,
          Day.sunday : false,
        },
        start_time: TimeOfDay.now(),
        end_time: TimeOfDay.now()
    );
  }

  String printStartHour(){
    String s_hour = addLeadingZeroIfNeeded(start_time.hour);
    String s_minute = addLeadingZeroIfNeeded(start_time.minute);
    return "${s_hour}h${s_minute}";
  }

  String printEndHour(){
    String e_hour = addLeadingZeroIfNeeded(end_time.hour);
    String e_minute = addLeadingZeroIfNeeded(end_time.minute);
    return "${e_hour}h${e_minute}";
  }

  String addLeadingZeroIfNeeded(int value) {
    if (value < 10) {
      return '0$value';
    }
    return value.toString();
  }

  @override
  bool isActive() {
    Day today = getAllDays()[DateTime.now().weekday - 1];
    TimeOfDay now = TimeOfDay.now();
    bool after_start = now.isAfter(start_time);
    bool before_end = now.isBefore(end_time);
    return repeated_days[today]! && after_start && before_end && super.isActive();
  }

  @override
  Map<String, String> toMap() {
    final String text = repeated_days.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key.position)
        .join('|');
    text[text.length - 1] == '|';
    return {
      ...super.toMap(),
      "repeated_days" : text,
      "hour_start_block" : "${start_time.hour.toString()}:${start_time.minute.toString()}",
      "hour_end_block" : "${end_time.hour.toString()}:${end_time.minute.toString()}"
    };
  }
}