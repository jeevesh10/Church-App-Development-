import 'package:flutter/material.dart';
import '../../core/app_export.dart';

class ChatDetailPage extends StatefulWidget {
  final String title;
  const ChatDetailPage({Key? key, required this.title}) : super(key: key);

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = <String>[];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appTheme.black_900),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: appTheme.whiteCustom,
        elevation: 0,
      ),
      backgroundColor: appTheme.white_A700,
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16.h),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 8.h),
                    padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Color(0xFF2E6AFE),
                      borderRadius: BorderRadius.circular(12.h),
                    ),
                    child: Text(
                      _messages[index],
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.h, 8.h, 12.h, 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24.h)),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 12.h),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.h),
                  IconButton(
                    icon: Icon(Icons.send, color: Color(0xFF2E6AFE)),
                    onPressed: () {
                      final text = _controller.text.trim();
                      if (text.isNotEmpty) {
                        setState(() {
                          _messages.add(text);
                        });
                        _controller.clear();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



