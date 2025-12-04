import 'package:flutter/material.dart'

Future _pilihMimimal1ItemDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Pilih Minimal 1 Item'),
          content: Text('Silakan pilih minimal 1 item sebelum melanjutkan.'),
          actions: [
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }