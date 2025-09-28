import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import 'package:pay_nic/Navigation/drawer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _userMessage = TextEditingController();

  static const apiKey = "AIzaSyABf8wYIE8BLdYFZH18bxOYxUYAWuu5KCQ";

  late final GenerativeModel model;
  final List<Message> _messages = [];
  bool isLoading = false;

  final ScrollController _suggestionsScrollController = ScrollController();

  final List<String> promptsPredefinidos = [
    "¿Cuáles son los pasos para iniciar un negocio en Juigalpa, Nicaragua?",
    "¿Qué tipos de emprendimientos son comunes en Juigalpa?",
    "¿Qué fuentes de financiamiento existen para emprendedores en Juigalpa?",
    "¿Cómo hacer un estudio de mercado local en Juigalpa?",
    "¿Qué estrategias de marketing funcionan mejor en Juigalpa?",
    "¿Cómo registrar legalmente una empresa en Juigalpa, Nicaragua?",
    "¿Qué instituciones apoyan a emprendedores en Juigalpa?",
  ];

  @override
  void initState() {
    super.initState();
    model = GenerativeModel(model: 'gemini-2.0-flash', apiKey: apiKey);
  }

  Future<void> sendMessage() async {
    final userText = _userMessage.text.trim();
    if (userText.isEmpty) return;

    _userMessage.clear();

    if (!mounted) return;
    setState(() {
      _messages.add(
        Message(isUser: true, message: userText, date: DateTime.now()),
      );
      isLoading = true;
    });

    if (!esSobreEmprendimiento(userText)) {
      setState(() {
        _messages.add(
          Message(
            isUser: false,
            message:
                "Solo puedo responder preguntas relacionadas con emprendimiento en Juigalpa, Nicaragua.",
            date: DateTime.now(),
          ),
        );
        isLoading = false;
      });
      return;
    }

    try {
      final prompt = "$userText\nPor favor, responde de forma breve y concisa.";
      final response = await model.generateContent([Content.text(prompt)]);

      setState(() {
        _messages.add(
          Message(
            isUser: false,
            message: response.text ?? "No se pudo obtener respuesta.",
            date: DateTime.now(),
          ),
        );
        isLoading = false;
      });
    } catch (e, stacktrace) {
      print("ERROR: $e\n$stacktrace");
      _showError("Ocurrió un error al procesar tu mensaje.");
      setState(() {
        isLoading = false;
      });
    }
  }

  bool esSobreEmprendimiento(String mensaje) {
    final mensajeLower = mensaje.toLowerCase();
    return mensajeLower.contains("juigalpa") ||
        mensajeLower.contains("nicaragua");
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const DrawerApp(),
      appBar: AppBar(
        title: const Text('Asistente PayNic'),
        backgroundColor: const Color(0xFF71DD43),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Lista de mensajes
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(8),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[_messages.length - 1 - index];
                  return MessageWidget(
                    isUser: message.isUser,
                    message: message.message,
                    date: DateFormat('HH:mm').format(message.date),
                  );
                },
              ),
            ),

            // Loader premium
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 800),
                  tween: Tween(begin: 0.8, end: 1.0),
                  curve: Curves.easeInOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 241, 255, 232),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.green.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.shade100,
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color.fromARGB(255, 122, 189, 38),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Generando respuesta...",
                              style: TextStyle(
                                color: Color.fromARGB(255, 70, 112, 20),
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Sugerencias
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8,
              ),
              child: ExpansionTile(
                title: const Text(
                  "Sugerencias para preguntar",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 49, 87, 15),
                  ),
                ),
                iconColor: Colors.green,
                collapsedIconColor: Colors.green,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade100),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Scrollbar(
                      thumbVisibility: true,
                      controller: _suggestionsScrollController,
                      child: ListView.builder(
                        controller: _suggestionsScrollController,
                        itemCount: promptsPredefinidos.length,
                        itemBuilder: (context, index) {
                          final prompt = promptsPredefinidos[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.lightbulb_outline,
                                color: Colors.green,
                              ),
                              title: Text(
                                prompt,
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () {
                                setState(() {
                                  _userMessage.text = prompt;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Campo de entrada
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _userMessage,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        labelText:
                            "Pide conceptos de emprendimiento en Juigalpa, Nicaragua",
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    padding: const EdgeInsets.all(15),
                    iconSize: 30,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        const Color.fromARGB(255, 107, 177, 2),
                      ),
                      foregroundColor: WidgetStateProperty.all(
                        const Color.fromARGB(255, 250, 250, 250),
                      ),
                      shape: WidgetStateProperty.all(const CircleBorder()),
                    ),
                    onPressed: sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageWidget extends StatelessWidget {
  final bool isUser;
  final String message;
  final String date;

  const MessageWidget({
    super.key,
    required this.isUser,
    required this.message,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      margin: EdgeInsets.symmetric(
        vertical: 15,
      ).copyWith(left: isUser ? 100 : 10, right: isUser ? 10 : 100),
      decoration: BoxDecoration(
        color:
            isUser
                ? const Color.fromARGB(255, 184, 240, 121)
                : const Color.fromARGB(255, 206, 253, 152),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(10),
          bottomLeft: isUser ? const Radius.circular(10) : Radius.zero,
          topRight: const Radius.circular(10),
          bottomRight: isUser ? Radius.zero : const Radius.circular(10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: const TextStyle(color: Colors.black)),
          Text(date, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class Message {
  final bool isUser;
  final String message;
  final DateTime date;

  Message({required this.isUser, required this.message, required this.date});
}