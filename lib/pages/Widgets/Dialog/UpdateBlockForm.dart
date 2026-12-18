import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/items/BlockType.dart';
import 'package:hiro_app/items/Days.dart';
import 'package:hiro_app/items/blocks/PriorityBlock.dart';
import 'package:hiro_app/items/blocks/TempBlock.dart';
import 'package:hiro_app/items/blocks/TotalBlock.dart';
import 'package:intl/intl.dart';

import '../../../db/DbHelper.dart';
import '../../../items/blocks/Block.dart';

class UpdateBlockForm extends StatefulWidget {
  final Block block;

  const UpdateBlockForm({super.key, required this.block});

  @override
  State<UpdateBlockForm> createState() => _UpdateBlockFormState();
}

class _UpdateBlockFormState() extends State<UpdateBlockForm> {
  late Blocktype dropdown_value = widget.block.blocktype;
  late bool block_active = widget.block.isActive();
  late int hoursController = 0;
  late int minutesController = 0;
  late TimeOfDay start_time_controller = TimeOfDay.now();
  late TimeOfDay end_time_controller = TimeOfDay.now();
  late Map<Day, bool> repeated_days = {
    Day.monday: false,
    Day.tuesday: false,
    Day.wednesday: false,
    Day.thursday: false,
    Day.friday: false,
    Day.sunday: false,
    Day.saturday: false,
  };
  late List<int> old_selected_days = [];
  final LanguageHandler lh = LanguageHandler.instance;
  late int temp_start_time = DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    final block = widget.block;
    switch (block.blocktype) {
      case Blocktype.total:
        return;
      case Blocktype.temp:
        final TemporaryBlock temp = TemporaryBlock.fromBlock(block);
        temp_start_time = temp.start_time;
        block as TemporaryBlock;
        final total = Duration(milliseconds: block.end_time - block.start_time);
        hoursController = total.inHours.clamp(0, 23);
        minutesController = total.inMinutes.remainder(60);
      case Blocktype.priority:
        block as PriorityBlock;
        start_time_controller = block.start_time;
        end_time_controller = block.end_time;
        block.repeated_days.forEach((day, value) {
          (value) ? old_selected_days.add(day.position) : null;
          repeated_days[day] = value;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Image.network(
        alignment: AlignmentGeometry.center,
        'https://www.google.com/s2/favicons?domain=${widget.block.target.getImagePath()}&sz=40',
        width: 40,
        height: 40,
        errorBuilder: (context, error, stack) => const Icon(Icons.language),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('URL :'),
              TextField(
                readOnly: true,
                obscureText: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: widget.block.target.getName(),
                ),
              ),
              Row(
                children: [
                  Text(lh.text('update_block_type')),
                  Padding(padding: EdgeInsetsGeometry.all(8.0)),
                  DropdownButton<Blocktype>(
                    value: dropdown_value,
                    items: Blocktype.allBlockTypes()
                        .map<DropdownMenuItem<Blocktype>>((Blocktype item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(lh.getBlockTypeName(item)),
                          );
                        })
                        .toList(),
                    onChanged: (newValue) => {
                      if (newValue != null)
                        {
                          setState(() {
                            dropdown_value = newValue;
                          }),
                        },
                    },
                  ),
                ],
              ),
              switchBlockUI(dropdown_value),

              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(lh.text('cancel_btn')),
                  ),
                  TextButton(
                    onPressed: () async {
                      String msg = await updateBlock();
                      Fluttertoast.showToast(msg: msg);
                      Navigator.pop(context);
                    },
                    child: Text(lh.text('submit_btn')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget switchBlockUI(Blocktype blockType) {
    switch (blockType) {
      case Blocktype.total:
        return _totalBlockFormUI();
      case Blocktype.temp:
        return _temporaryBlockFormUI();
      case Blocktype.priority:
        return _priorityBlockFormUI();
    }
  }

  Widget _totalBlockFormUI() {
    return Row(
      children: [
        Text(LanguageHandler.instance.text('is_active')),
        Switch(
          value: block_active,
          onChanged: (value) => {
            setState(() {
              block_active = value;
            }),
          },
        ),
      ],
    );
  }

  Future<String> updateBlock() async {
    Block newBlock;

    switch (dropdown_value) {
      case Blocktype.total:
        newBlock = TotalBlock(
          pause: widget.block.pause,
          block_uuid: widget.block.block_uuid,
          target: widget.block.target,
          total_block: block_active,
        );
      case Blocktype.temp:
        TemporaryBlock oldBlock = TemporaryBlock.fromBlock(widget.block);
        newBlock = TemporaryBlock(
          pause: widget.block.pause,
          block_uuid: widget.block.block_uuid,
          target: widget.block.target,
          end_time:
              oldBlock.start_time +
              Duration(
                hours: hoursController,
                minutes: minutesController,
              ).inMilliseconds,
          start_time: oldBlock.start_time,
        );
      case Blocktype.priority:
        newBlock = PriorityBlock(
          pause: widget.block.pause,
          target: widget.block.target,
          block_uuid: widget.block.block_uuid,
          repeated_days: repeated_days,
          start_time: start_time_controller,
          end_time: end_time_controller,
        );
    }
    InsertResult res = await DbHelper.instance.updateBlock(newBlock);
    switch (res) {
      case InsertResult.ok:
        return LanguageHandler.instance.text('popup_update_block_ok');
      case InsertResult.error:
        return 'Error while updating';
      case InsertResult.duplicate:
        return 'This block already exist';
    }
  }

  String addLeadingZeroIfNeeded(int value) {
    if (value < 10) {
      return '0$value';
    }
    return value.toString();
  }

  void resetStartTime(){
    setState(() {
      temp_start_time = DateTime.now().millisecondsSinceEpoch;
    });
  }

  Widget _temporaryBlockFormUI() {
    final DateTime end = DateTime.fromMillisecondsSinceEpoch(temp_start_time +
        Duration(hours: hoursController, minutes: minutesController)
            .inMilliseconds);
    final LanguageHandler lang = LanguageHandler.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${lang.text('update_block_time_info')}'
          '${end.day} ${DateFormat("MMMM").format(end)} ${lang.text('at')} '
          '${addLeadingZeroIfNeeded(end.hour)}h${addLeadingZeroIfNeeded(end.minute)}',
        ),
        Center(
          child : ElevatedButton(
              onPressed: (){resetStartTime();},
              child: Text(lh.text('reset_time_to_now'))
          ),
        ),
        Row(
          children: [
            Text(lang.text('update_block_duration')),
            Padding(padding: EdgeInsetsGeometry.all(8.0)),
            TextButton(
              onPressed: () async {
                TimeOfDay? new_time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: hoursController,
                    minute: minutesController,
                  ),
                );
                if (new_time != null) {
                  setState(() {
                    minutesController = new_time.minute;
                    hoursController = new_time.hour;
                  });
                }
              },

              child: Text(
                '${addLeadingZeroIfNeeded(hoursController)}:${addLeadingZeroIfNeeded(minutesController)}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _priorityBlockFormUI() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(lh.text('from')),
            TextButton(
              child: Text(
                "${addLeadingZeroIfNeeded(start_time_controller.hour)}h${addLeadingZeroIfNeeded(start_time_controller.minute)}",
              ),
              onPressed: () async {
                TimeOfDay? startTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                setState(() {
                  if (startTime != null) {
                    start_time_controller = startTime;
                  }
                });
              },
            ),
            Text(lh.text('to')),
            TextButton(
              child: Text(
                "${addLeadingZeroIfNeeded(end_time_controller.hour)}h${addLeadingZeroIfNeeded(end_time_controller.minute)}",
              ),
              onPressed: () async {
                TimeOfDay? selected_end_time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                setState(() {
                  if (selected_end_time != null) {
                    end_time_controller = selected_end_time;
                  }
                });
              },
            ),
          ],
        ),
        Text(lh.text('update_days_selection')),

        LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = constraints.maxWidth / 2;
            return Wrap(
              children: [
                for (final day in getAllDays())
                  SizedBox(
                    width: tileWidth,
                    child: ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      onTap: () => setState(() {
                        repeated_days[day] = !(repeated_days[day] ?? false);
                      }),
                      leading: Checkbox(
                        value: repeated_days[day] ?? false,
                        onChanged: (val) {
                          if (val == null) return;
                          setState(() => repeated_days[day] = val);
                        },
                      ),
                      title: Text(lh.getDayName(day)),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
