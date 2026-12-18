import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hiro_app/db/DbHelper.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/pages/Widgets/Dialog/DeleteBlockDialog.dart';
import 'package:hiro_app/pages/Widgets/Dialog/InformationBlockForm.dart';
import 'package:hiro_app/pages/Widgets/Dialog/UpdateBlockForm.dart';

import '../items/DisplayMode.dart';
import '../items/blocks/Block.dart';
import '../items/Content.dart';
import 'Widgets/Dialog/AddBlockForm.dart';

class BlockPage extends StatefulWidget {
  const BlockPage({super.key});

  @override
  State<BlockPage> createState() => _BlockPageState();
}

class _BlockPageState extends State<BlockPage> {
  List<Block> blocks = <Block>[];
  final LanguageHandler lh = LanguageHandler.instance;
  final Set<Content> _expanded = {};
  late Map<Content, List<Block>> groups = _generateGroups();
  late List<Content> targets = groups.keys.toList();
  late List<List<Block>> block_lists = groups.values.toList();
  DisplayMode displayMode = DisplayMode.allDisplays().first;

  Map<Content, List<Block>> _generateGroups() {
    Map<Content, List<Block>> groups = {};
    for (final b in blocks) {
      if (groups[b.target] == null) {
        groups[b.target] = [b];
      } else {
        groups[b.target]?.add(b);
      }
    }
    return groups;
  }

  Future<void> _fetchBlocks() async {
    final List<Block> blocksMaps = await DbHelper.instance.selectAllBlocks();
    if (!mounted) return;
    setState(() {
      blocks = blocksMaps;
      groups = _generateGroups();
      targets = groups.keys.toList();
      block_lists = groups.values.toList();
      _expanded.removeWhere((c) => !groups.containsKey(c));
    });
  }

  Future<String> _pauseBlock(Block block) async {
    block.pause = block.pause ? false : true;
    InsertResult res = await DbHelper.instance.updateBlock(block);
    switch (res) {
      case (InsertResult.ok):
        if (block.pause) {
          return lh.text('popup_paused_block_ok');
        }
        return lh.text('popup_restart_block_ok');
      case (InsertResult.error):
        return "Error";
      default:
        return "Unexpected error happened";
    }
  }

  Future<void> _deleteBlock(Block block) async {
    try {
      final action = await showDialog(
        context: context,
        builder: (BuildContext context) {
          return DeleteBlockDialog();
        },
      );
      if (action != 'delete') {
        return;
      }
      InsertResult res = await DbHelper.instance.deleteBlock(block);
      String msg = "";
      switch (res) {
        case (InsertResult.ok):
          msg = lh.text('popup_delete_block_ok');
        case (InsertResult.error):
          msg = "Error";
        default:
          msg = "Unexpected error happened";
      }
      Fluttertoast.showToast(msg: msg);
      await _fetchBlocks();
    } catch (err) {
      Fluttertoast.showToast(msg: err.toString());
      print(err.toString());
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBlocks();
  }

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) return noBlocksWidget(context);
    return Scaffold(
      body: Column(
        children: [
          Center(
            child: SegmentedButton(
              showSelectedIcon: false,
              segments: <ButtonSegment<DisplayMode>>[
                for (final d in DisplayMode.allDisplays())
                  ButtonSegment(icon: Icon(d.icon), value: d),
              ],
              selected: {displayMode},
              onSelectionChanged: (Set<DisplayMode> new_val) {
                setState(() {
                  displayMode = new_val.first;
                });
              },
            ),
          ),
          Expanded(child: switchByDisplayMode(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await _addBlock(context);
        },
      ),
    );
  }

  Future<void> _addBlock(BuildContext context, {String? url}) async {
    await showModalBottomSheet<Map<String, String?>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SizedBox(
        height: double.infinity,
        child: AddBlockForm(url: url),
      ),
    );
    await _fetchBlocks();
  }

  ListView switchByDisplayMode(BuildContext context) {
    switch (displayMode) {
      case DisplayMode.list:
        return listBlocksWidget(context);
      case DisplayMode.group:
        return groupedBlocksWidget(context);
    }
  }

  ListView groupedBlocksWidget(BuildContext context) {
    return ListView.builder(
      itemCount: targets.length,
      itemBuilder: (c, idx) {
        bool isOn = false;
        bool isPaused = false;
        for (final b in block_lists[idx]) {
          if (b.isActive() && !isOn) {
            isOn = true;
            if (b.pause) {
              isPaused = true;
            } else {
              isPaused = false;
            }
          }
        }
        final isOpen = _expanded.contains(targets[idx]);
        return ExpansionTile(
          initiallyExpanded: isOpen,
          leading: Image.network(
            'https://www.google.com/s2/favicons?domain=${targets[idx].getImagePath()}&sz=40',
            width: 40,
            height: 40,
            errorBuilder: (context, error, stack) => const Icon(Icons.language),
          ),
          title: Text(targets[idx].getName()),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () async {
                  await _addBlock(context, url: targets[idx].getName());
                },
                icon: Icon(color: Colors.green, Icons.add_circle_outline),
              ),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isOn
                      ? (isPaused ? Colors.orange : Colors.green)
                      : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isOpen
                    ? Icons.arrow_drop_up_outlined
                    : Icons.arrow_drop_down_outlined,
              ),
            ],
          ),
          onExpansionChanged: (open) {
            setState(() {
              open
                  ? _expanded.add(targets[idx])
                  : _expanded.remove(targets[idx]);
            });
          },
          children: [
            for (final block in block_lists[idx])
              ListTile(
                contentPadding: const EdgeInsets.only(left: 72, right: 16),
                // décale sous le titre
                title: Text(block.getName()),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: block.isActive()
                            ? block.pause
                                  ? Colors.orange
                                  : Colors.green
                            : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        final pause = blocks[idx].pause;
                        if (!block.isActive() && !pause) {
                          Fluttertoast.showToast(
                            msg: lh.text("popup_pause_while_inactive"),
                          );
                          return;
                        }
                        String msg = await _pauseBlock(block);
                        Fluttertoast.showToast(msg: msg);
                        await _fetchBlocks();
                      },
                      icon: Icon(
                        color: block.pause ? Colors.green : Colors.orange,
                        block.pause
                            ? Icons.play_circle
                            : Icons.pause_circle_outline,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await _deleteBlock(block);
                      },
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
                onTap: () async {
                  final action = await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return InformationBlockForm(block: block);
                    },
                  );
                  if (action == 'edit' && mounted) {
                    await showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return UpdateBlockForm(block: block);
                      },
                    );
                  }
                  await _fetchBlocks();
                },
              ),
          ],
        );
      },
    );
  }

  ListView listBlocksWidget(BuildContext context) {
    return ListView.builder(
      itemCount: blocks.length,
      itemBuilder: (c, idx) {
        return ListTile(
          onTap: () async {
            final action = await showDialog(
              context: context,
              builder: (BuildContext context) {
                return InformationBlockForm(block: blocks[idx]);
              },
            );
            if (action == 'edit' && mounted) {
              await showDialog(
                context: context,
                builder: (BuildContext context) {
                  return UpdateBlockForm(block: blocks[idx]);
                },
              );
            }
            await _fetchBlocks();
          },
          leading: Image.network(
            'https://www.google.com/s2/favicons?domain=${blocks[idx].target.getImagePath()}&sz=40',
            width: 40,
            height: 40,
            errorBuilder: (context, error, stack) => const Icon(Icons.language),
          ),
          title: Text(blocks[idx].target.getName()),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: blocks[idx].isActive()
                      ? blocks[idx].pause
                            ? Colors.orange
                            : Colors.green
                      : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              IconButton(
                onPressed: () async {
                  final pause = blocks[idx].pause;
                  if (!blocks[idx].isActive() && pause) {
                    Fluttertoast.showToast(
                      msg: lh.text("popup_pause_while_inactive"),
                    );
                    return;
                  }
                  String msg = await _pauseBlock(blocks[idx]);
                  Fluttertoast.showToast(msg: msg);
                  await _fetchBlocks();
                },
                icon: Icon(
                  color: blocks[idx].pause ? Colors.green : Colors.orange,
                  blocks[idx].pause
                      ? Icons.play_circle
                      : Icons.pause_circle_outline,
                ),
              ),
              IconButton(
                onPressed: () async {
                  await _deleteBlock(blocks[idx]);
                },
                icon: Icon(Icons.delete),
              ),
            ],
          ),
        );
      },
    );
  }

  Scaffold noBlocksWidget(BuildContext context) {
    return Scaffold(
      body: Center(
        heightFactor: 20,
        child: IconButton(
          color: Colors.grey,
          icon: Icon(Icons.add, size: 50),
          onPressed: () async {
            await showModalBottomSheet<Map<String, String?>>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => SizedBox(
                height: double.infinity,
                child: const AddBlockForm(),
              ),
            );
            await _fetchBlocks();
          },
        ),
      ),
    );
  }
}
