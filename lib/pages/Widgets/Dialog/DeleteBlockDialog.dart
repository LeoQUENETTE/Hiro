import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hiro_app/db/LanguageHandler.dart';

class DeleteBlockDialog extends StatefulWidget {
  const DeleteBlockDialog({super.key});

  @override
  State<DeleteBlockDialog> createState() => _DeleteBlockDialogState();
}

class _DeleteBlockDialogState() extends State<DeleteBlockDialog> {
  LanguageHandler lh = LanguageHandler.instance;
  @override
  Widget build(BuildContext context) {

    return AlertDialog(
      content: Padding(
        padding: EdgeInsetsGeometry.directional(start: 5, end: 5),
        child: Text(
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w400

          ),
            lh.text('delete_block_confirmation')
        ),
      ),
      actions: [
        ElevatedButton(child: Text(lh.text('cancel_btn')),onPressed: (){
          Navigator.pop(context, 'cancel');
        },),
        ElevatedButton(
          style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.red)),
          child: Text(style: TextStyle(color: Colors.white),lh.text('delete_btn')),onPressed: (){
          Navigator.pop(context, 'delete');
        },)
      ],
      actionsAlignment: MainAxisAlignment.spaceBetween,
    );
  }

}