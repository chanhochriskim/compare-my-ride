import 'package:flutter/material.dart';
import 'package:boilertickets/api_handler.dart';
import 'package:qna_api/qna_api.dart';
import 'package:built_collection/built_collection.dart';

class EventQAWidget extends StatefulWidget {
  final String eventId;
  final bool isHost;

  const EventQAWidget({
    super.key,
    required this.eventId,
    required this.isHost,
  });

  @override
  State<EventQAWidget> createState() => _EventQAWidgetState();
}

class _EventQAWidgetState extends State<EventQAWidget> {
  List<Qna> _questions = [];
  final TextEditingController _questionController = TextEditingController();
  final Map<String, TextEditingController> _answerControllers = {};

  bool _loading = false;
  bool _submitting = false;

  // Banner state
  String? _bannerMessage;
  bool _bannerSuccess = true;

  @override
  void initState() {
    super.initState();
    _loadQna();
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _answerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadQna() async {
    setState(() => _loading = true);

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final response = await api.eventIdQnaGet(eventId: widget.eventId);

      final List<Qna> data = (response.data as BuiltList<Qna>?)?.toList() ?? [];
      if (mounted) setState(() => _questions = data);
    } catch (e) {
      print("Failed loading Q&A: $e");
      if (mounted) {
        setState(() {
          _bannerMessage = "Failed loading Q&A: $e";
          _bannerSuccess = false;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitQuestion() async {
    final questionText = _questionController.text.trim();
    if (questionText.isEmpty) {
      setState(() {
        _bannerMessage = "Please enter a question";
        _bannerSuccess = false;
      });
      return;
    }

    setState(() => _submitting = true);

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final body = QnaCreate((b) => b..content = questionText);

      await api.eventIdQnaPost(eventId: widget.eventId, qnaCreate: body);
      _questionController.clear();

      if (mounted) {
        setState(() {
          _bannerMessage = "Question posted successfully!";
          _bannerSuccess = true;
        });
      }

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _bannerMessage = null);
      });

      await _loadQna();
    } catch (e) {
      if (mounted) {
        setState(() {
          _bannerMessage = "Failed to post question: $e";
          _bannerSuccess = false;
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitAnswer(String questionId) async {
    final controller = _answerControllers[questionId];
    final answerText = controller?.text.trim() ?? '';

    if (answerText.isEmpty) {
      setState(() {
        _bannerMessage = "Please enter an answer";
        _bannerSuccess = false;
      });
      return;
    }

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final body = QnaCreate((b) => b..content = answerText);

      await api.eventIdQnaQuestionIdPost(
        eventId: widget.eventId,
        questionId: questionId,
        qnaCreate: body,
      );

      controller?.clear();

      if (mounted) {
        setState(() {
          _bannerMessage = "Answer submitted successfully!";
          _bannerSuccess = true;
        });
      }

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _bannerMessage = null);
      });

      await _loadQna();
    } catch (e) {
      if (mounted) {
        setState(() {
          _bannerMessage = "Failed to submit answer: $e";
          _bannerSuccess = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ----------------- Banner on top -----------------
        if (_bannerMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: _bannerSuccess ? Colors.green[100] : Colors.red[100],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _bannerMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _bannerSuccess ? Colors.green[900] : Colors.red[900],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Q&A",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),

        // Question posting form
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ask a Question",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _questionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "What would you like to know?",
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _submitting ? null : _submitQuestion,
                    icon: _submitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_comment),
                    label: Text(_submitting ? "Posting..." : "Post Question"),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          ),

        if (!_loading && _questions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.question_answer_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No questions yet. Be the first to ask!",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

        if (!_loading && _questions.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _questions.length,
            itemBuilder: (context, i) {
              final q = _questions[i];
              final qId = q.qnaId!;

              _answerControllers.putIfAbsent(qId, () => TextEditingController());

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.help_outline,
                              color: Theme.of(context).primaryColor, size: 24),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              q.content ?? "(No question text)",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (q.answers != null && q.answers!.isNotEmpty)
                        const Divider(),
                      if (q.answers != null && q.answers!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Answers (${q.answers!.length})",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 8),
                              ...q.answers!.map((a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.subdirectory_arrow_right,
                                          size: 20,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            a.content ?? "(No answer text)",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[800],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text(
                        "Your Answer",
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _answerControllers[qId],
                        maxLines: 2,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: "Share your response...",
                          contentPadding: EdgeInsets.all(12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () => _submitAnswer(qId),
                          icon: const Icon(Icons.send, size: 18),
                          label: const Text("Submit Answer"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
