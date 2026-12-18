import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hiro_app/db/LanguageHandler.dart';
import 'package:hiro_app/pages/Widgets/ProfilePageEntry.dart';

import '../db/DbHelper.dart';
import 'Widgets/LanguageWidget.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
        listenable: LanguageHandler.instance,
        builder: (context, _ ){
          final lh = LanguageHandler.instance;
          final entries = <ProfileEntry>[
            ProfileEntry(
              lh.text('profile_uuid_title'),
                  (_) => Row(children: [
                Expanded(
                  child: TextField(
                    readOnly: true,
                    controller: TextEditingController(text: DbHelper.user_uuid),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: DbHelper.user_uuid)),
                  icon: const Icon(Icons.copy),
                ),
              ]),
            ),
            ProfileEntry(
              lh.text('profile_lang_title'),
              (_) => DropdownMenu<String>(
                initialSelection: lh.lang,
                dropdownMenuEntries: LanguageWidget.entries,
                onSelected: (v) async{
                  if (v != null) await lh.setLanguage(v); // pas de setState nécessaire
                },
              ),
            ),
          ];

          return Padding(
            padding: EdgeInsetsGeometry.directional(top: 8, start: 20, end: 20),
            child:  ListView(
              children: [
                for (final entry in entries)
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start  ,
                      children: [
                        Text(
                          style: TextStyle(fontSize: 20),
                          entry.label),
                        entry.builder(context),
                        Padding(padding: EdgeInsetsGeometry.directional(bottom: 8),)
                      ]),
              ],
            )
          );
        }
    );

  }
}