import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/items/BlockType.dart';
import 'package:hiro_app/items/Days.dart';
import 'package:hiro_app/items/blocks/PriorityBlock.dart';
import 'package:hiro_app/items/TargetType.dart';
import 'package:hiro_app/items/blocks/TempBlock.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../db/DbHelper.dart';
import '../../../items/blocks/Block.dart';
import '../../../items/Content.dart';
import '../../../items/blocks/TotalBlock.dart';

class AddBlockForm extends StatefulWidget {
  final String? url;
  const AddBlockForm({super.key, this.url});

  @override
  State<AddBlockForm> createState() => _AddBlockFormState();
}

class _AddBlockFormState() extends State<AddBlockForm> {
  final url_controller = TextEditingController();
  final app_name_controller = TextEditingController();
  final LanguageHandler lh = LanguageHandler.instance;

  static const List<String> targetTypes = ['Website', 'Application'];
  Widget? blockTypeWidget;
  TargetType targetType = TargetType.allTargetTypes().first;
  Blocktype blockType = Blocktype.allBlockTypes().first;
  int hour = 0;
  int minute = 0;
  bool loops = false;
  Map<Day, bool> repeated_days = {
    Day.monday: false,
    Day.tuesday: false,
    Day.wednesday: false,
    Day.thursday: false,
    Day.friday: false,
    Day.sunday: false,
    Day.saturday: false,
  };
  TimeOfDay start_time = TimeOfDay.now();
  TimeOfDay end_time = TimeOfDay.now();

  @override
  void initState() {
    setState(() {
      if (widget.url != null) {url_controller.text = widget.url!;}
      start_time = TimeOfDay.now();
      end_time = TimeOfDay.now();
    });
    super.initState();
  }

  @override
  void dispose() {
    url_controller.dispose();
    app_name_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  8,
                  8,
                  8,
                  8 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: <Widget>[
                    Center(
                      child: SegmentedButton<TargetType>(
                          showSelectedIcon: false,
                          segments: <ButtonSegment<TargetType>>[
                            for (final t in TargetType.allTargetTypes())
                              ButtonSegment(
                                  label: Text(lh.getTargetName(t)),
                                  icon: null,
                                  value: t,
                              )
                          ],
                          selected: {targetType},
                          onSelectionChanged: (Set<TargetType> newSelection ){
                            setState(() {
                              targetType = newSelection.first;
                            });
                          },
                      ),
                    ),
                    ?_buildTargetTypeForm(),
                    Center(
                      child: SegmentedButton(
                        showSelectedIcon: false,
                        segments: <ButtonSegment<Blocktype>>[
                          for (final b in Blocktype.allBlockTypes())
                            ButtonSegment(
                              label: Text(lh.getBlockTypeName(b)),
                              value: b
                            )
                        ],
                        selected: {blockType},
                        onSelectionChanged: (Set<Blocktype> newSelection){
                          setState(() {
                            blockType = newSelection.first;
                          });
                        },
                      )
                    ),
                    ?_buildBlockTypeForm(),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  8,
                  0,
                  8,
                  8 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () async {
                      final msg = await addBlockOnClick();
                      Fluttertoast.showToast(msg: msg);
                    },
                    child: Text(lh.text("submit_btn")),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget? _buildTargetTypeForm() {
    switch (targetType) {
      case TargetType.website:
        return websiteFormUI();
      case TargetType.application:
        return appFormUI();
    }
  }

  Widget? _buildBlockTypeForm() {
    switch (blockType) {
      case Blocktype.total:
        return null;
      case Blocktype.temp:
        return tempBlockFormUI(
          onHourChanged: (v) => setState(() => hour = v),
          onMinuteChanged: (v) => setState(() => minute = v),
        );
      case Blocktype.priority:
        return priorityBlockFormUI();
    }
  }

  Widget websiteFormUI() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(lh.text('add_url_field_title')),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: url_controller,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: (widget.url == null ) ? lh.text('add_url_field_hint') : widget.url,
              labelText: 'URL',
            ),
          ),
        ),
      ],
    );
  }

  Widget appFormUI() {
    return Text(lh.text('not_implemented'));
  }

  Widget tempBlockFormUI({
    required ValueChanged<int> onHourChanged,
    required ValueChanged<int> onMinuteChanged,
  }) {
    return Center(
      child: TextButton(
        onPressed: () async {
          TimeOfDay? new_time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(hour: 0, minute: 0),
          );
          if (new_time != null) {
            onHourChanged(new_time.hour);
            onMinuteChanged(new_time.minute);
          }
        },
        child: Text(
          '${lh.text('update_block_duration')} ${addLeadingZeroIfNeeded(hour)}:${addLeadingZeroIfNeeded(minute)}',
        ),
      ),
    );
  }

  Widget priorityBlockFormUI() {
    return Padding(
      padding: EdgeInsetsGeometry.directional(start: 10, end: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(lh.text('from')),
              TextButton(
                child: Text(
                  "${addLeadingZeroIfNeeded(start_time.hour)}h${addLeadingZeroIfNeeded(start_time.minute)}",
                ),
                onPressed: () async {
                  TimeOfDay? startTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  setState(() {
                    if (startTime != null) {
                      start_time = startTime;
                    }
                  });
                },
              ),
              Text(lh.text('to')),
              TextButton(
                child: Text(
                  "${addLeadingZeroIfNeeded(end_time.hour)}h${addLeadingZeroIfNeeded(end_time.minute)}",
                ),
                onPressed: () async {
                  TimeOfDay? selected_end_time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  setState(() {
                    if (selected_end_time != null) {
                      end_time = selected_end_time;
                    }
                  });
                },
              ),
            ],
          ),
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
      ),
    );
  }

  String addLeadingZeroIfNeeded(int value) {
    if (value < 10) {
      return '0$value';
    }
    return value.toString();
  }

  Future<Website> _getWebsite() async {
    if (url_controller.value.text.isEmpty) {
      throw lh.text('err_url_empty');
    }
    Website newWebsite = Website(
      uuid: Uuid().v4(),
      url: url_controller.value.text.toLowerCase(),
      daily_consumption_minutes: 0,
      weekly_consumption_minutes: 0,
    );
    InsertResult res = await DbHelper.instance.insertWebsite(newWebsite);
    switch (res) {
      case InsertResult.ok:
        return newWebsite;
      case InsertResult.duplicate:
        try {
          return await DbHelper.instance.getWebsiteByURL(newWebsite.url);
        } on PostgrestException catch (e) {
          debugPrint('DB error while getting duplicate : ${e.message}');
          throw 'Error while fetching website data';
        }
      case InsertResult.error:
        throw 'Error while fetching website data';
    }
  }

  Future<String> _addTotalBlock(Content target) async {
    Block newBlock = TotalBlock(
      block_uuid: Uuid().v4(),
      target: target,
      pause: false,
      total_block: true,
    );
    InsertResult res = await DbHelper.instance.insertBlock(newBlock);
    switch (res) {
      case (InsertResult.ok):
        Navigator.of(context).pop();
        return lh.text('popup_add_block_ok');
      case (InsertResult.duplicate):
        return lh.text('popup_add_block_duplicate');
      case InsertResult.error:
        return 'Error while inserting';
    }
  }

  Future<String> _addTempBlock(Content target) async {
    Duration duration = Duration(hours: hour, minutes: minute);
    int now = DateTime.now().millisecondsSinceEpoch;
    Block newBlock = TemporaryBlock(
      pause: false,
      block_uuid: Uuid().v4(),
      target: target,
      start_time: now,
      end_time: now + duration.inMilliseconds,
    );
    InsertResult res = await DbHelper.instance.insertBlock(newBlock);
    switch (res) {
      case (InsertResult.ok):
        Navigator.of(context).pop();
        return lh.text('popup_add_block_ok');
      case (InsertResult.duplicate):
        return "Block already exists";
      case InsertResult.error:
        return 'Error while inserting';
    }
  }

  Future<String> _addProrityBlock(Content target) async {
    if (start_time.isAfter(end_time)) {
      return lh.text('popup_add_block_start_after_end');
    }
    PriorityBlock new_block = PriorityBlock(
      pause: false,
      target: target,
      block_uuid: Uuid().v4(),
      repeated_days: repeated_days,
      start_time: start_time,
      end_time: end_time,
    );
    InsertResult res = await DbHelper.instance.insertBlock(new_block);
    switch (res) {
      case (InsertResult.ok):
        Navigator.of(context).pop();
        return lh.text('popup_add_block_ok');
      case (InsertResult.duplicate):
        return lh.text('popup_add_block_duplicate');
      case InsertResult.error:
        return 'Error while inserting';
    }
  }

  Future<String> addBlockOnClick() async {
    Content target;
    switch (targetType) {
      case TargetType.website:
        try {
          target = await _getWebsite();
        } catch (e) {
          return e.toString();
        }
      case TargetType.application:
        return lh.text('not_implemented');
    }

    switch (blockType) {
      case (Blocktype.total):
        return _addTotalBlock(target);
      case (Blocktype.temp):
        return _addTempBlock(target);
      case Blocktype.priority:
        return _addProrityBlock(target);
    }
  }
}
