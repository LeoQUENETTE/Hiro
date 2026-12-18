import 'package:flutter/material.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/items/BlockType.dart';
import 'package:hiro_app/items/blocks/PriorityBlock.dart';
import 'package:hiro_app/items/blocks/TempBlock.dart';

import '../../../items/Days.dart';
import '../../../items/blocks/Block.dart';

class InformationBlockForm extends StatefulWidget {
  final Block block;

  const InformationBlockForm({super.key, required this.block});

  @override
  State<InformationBlockForm> createState() => _InformationBlockFormState();
}

class _InformationBlockFormState() extends State<InformationBlockForm> {
  final LanguageHandler lh = LanguageHandler.instance;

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
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('URL :'),
              TextField(
                obscureText: true,
                readOnly: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: widget.block.target.getName(),
                ),
              ),
              Text(lh.text('info_block_type')),
              TextField(
                obscureText: true,
                readOnly: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: widget.block.getName(),
                ),
              ),
              Row(
                children: [
                  Text(lh.text('is_active')),
                  Switch(value: widget.block.isActive(), onChanged: (_) => {}),
                ],
              ),
              ?_printBlockTypeUI(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    onPressed: () => {Navigator.pop(context)},
                    child: Text(lh.text('close_btn')),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, 'edit');
                    },
                    child: Text(lh.text('update_btn')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatMs(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  Widget _temporaryBlockUI(TemporaryBlock block) {
    return Column(
      children: [
        Text('${lh.text('start_time')} : '),
        TextField(
          obscureText: true,
          readOnly: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: _formatMs(block.start_time),
          ),
        ),
        Text('${lh.text('end_time')} : '),
        TextField(
          obscureText: true,
          readOnly: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: _formatMs(block.end_time),
          ),
        ),
      ],
    );
  }

  Widget? _printBlockTypeUI() {
    switch (widget.block.blocktype) {
      case Blocktype.total:
        return null;
      case Blocktype.temp:
        return _temporaryBlockUI(widget.block as TemporaryBlock);
      case Blocktype.priority:
        return _priorityBlockUI(widget.block as PriorityBlock);
    }
  }



  Widget? _priorityBlockUI(PriorityBlock block) {
    return Column(
      children: [
        Text(
          '${lh.text('from')}'
          ' ${block.printStartHour()}'
          ' ${lh.text('to')}'
          ' ${block.printEndHour()}',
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
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(lh.getDayName(day)),
                      leading: Checkbox(
                        value: block.repeated_days[day],
                        onChanged: (_) {},
                      ),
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
