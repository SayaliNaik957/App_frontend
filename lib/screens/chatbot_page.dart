import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatbotPage extends StatefulWidget {
  final String touristId;

  ChatbotPage({required this.touristId});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  Future<void> sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    String userMessage = controller.text.trim();
    controller.clear();

    setState(() {
      messages.add({"role": "user", "text": userMessage});
    });

    final response = await http.post(
      Uri.parse("http://10.0.22.241:4000/api/chatbot/message"),


      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "message": userMessage,
        "tourist_id": widget.touristId
      }),
    );

    final data = jsonDecode(response.body);

    setState(() {
      messages.add({"role": "bot", "text": data["reply"]});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI Chatbot")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, i) {
                bool isUser = messages[i]["role"] == "user";
                return Container(
                  alignment:
                  isUser ? Alignment.centerRight : Alignment.centerLeft,
                  padding: EdgeInsets.all(8),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      messages[i]["text"]!,
                      style: TextStyle(
                          color: isUser ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration:
                  InputDecoration(hintText: "Type your message here..."),
                ),
              ),
              IconButton(
                icon: Icon(Icons.send),
                onPressed: sendMessage,
              )
            ],
          )
        ],
      ),
    );
  }
}
