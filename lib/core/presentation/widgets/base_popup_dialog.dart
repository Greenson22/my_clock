import 'package:flutter/material.dart';

class BasePopupDialog extends StatelessWidget {
  final Widget title;
  final Color themeColor;
  final Color titleColor;
  final Widget content;
  final Widget? footer;

  const BasePopupDialog({
    super.key,
    required this.title,
    required this.themeColor,
    required this.titleColor,
    required this.content,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: title,
          ),
          Flexible(child: content),
          const Divider(height: 1),
          footer ??
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor,
                      ),
                      child: Text('Tutup', style: TextStyle(color: titleColor)),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
