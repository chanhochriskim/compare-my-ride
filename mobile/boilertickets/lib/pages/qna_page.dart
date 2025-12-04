// qna_widget.dart
// Place this file in: lib/pages/qna_widget.dart

import "package:boilertickets/api_handler.dart";
import "package:flutter/material.dart";
import "package:events_api/events_api.dart";
import "package:built_collection/built_collection.dart";

class QnaWidget extends StatefulWidget {
  final String eventId;
  final bool isHost;
  final String? loggedInUsername;

  const QnaWidget({
    super.key,
    required this.eventId,
    required this.isHost,
    this.loggedInUsername,
  });

  @override
  State<QnaWidget> createState() => _QnaWidgetState();
}

class _QnaWidgetState extends State<QnaWidget> {
  final TextEditingController _questionController = TextEditingController();
  final Map<String, TextEditingController> _answerControllers = {};
  
  List<Qna> _qnaList = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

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
    setState(() => _isLoading = true);

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final response = await api.eventsEventIdQnaGet(eventId: widget.eventId);

      if (response.data != null) {
        setState(() {
          _qnaList = response.data!.toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _qnaList = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading Q&A: $e");
      setState(() {
        _qnaList = [];
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load Q&A')),
        );
      }
    }
  }

  Future<void> _submitQuestion() async {
    final content = _questionController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a question')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final qnaCreate = QnaCreate((b) => b..content = content);

      await api.eventsEventIdQnaPost(
        eventId: widget.eventId,
        qnaCreate: qnaCreate,
      );

      _questionController.clear();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question published successfully!')),
        );
      }

      // Reload Q&A
      await _loadQna();
    } catch (e) {
      print("Error submitting question: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to publish question')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _submitAnswer(String questionId) async {
    final controller = _answerControllers[questionId];
    if (controller == null) return;

    final content = controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an answer')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final api = ApiHandler.instance!.QnaApiHandle.getDefaultApi();
      final qnaCreate = QnaCreate((b) => b..content = content);

      await api.eventsEventIdQnaQuestionIdPost(
        eventId: widget.eventId,
        questionId: questionId,
        qnaCreate: qnaCreate,
      );

      controller.clear();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Answer submitted successfully!')),
        );
      }

      // Reload Q&A
      await _loadQna();
    } catch (e) {
      print("Error submitting answer: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit answer')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  TextEditingController _getAnswerController(String questionId) {
    if (!_answerControllers.containsKey(questionId)) {
      _answerControllers[questionId] = TextEditingController();
    }
    return _answerControllers[questionId]!;
  }

  List<Qna> _getQuestions() {
    return _qnaList.where((q) => q.parentId == null).toList();
  }

  List<Qna> _getAnswersForQuestion(String questionId) {
    return _qnaList.where((q) => q.parentId == questionId).toList();
  }

  @override
  Widget build(BuildContext context) {
    final questions = _getQuestions();

    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Q&A",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),

          // Host: Question submission form
          if (widget.isHost) ...[
            const SizedBox(height: 8),
            const Text(
              "Publish a Question:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _questionController,
                    decoration: const InputDecoration(
                      hintText: "Enter your question...",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    enabled: !_isSubmitting,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  onPressed: _isSubmitting ? null : _submitQuestion,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
          ],

          // Q&A List
          const SizedBox(height: 8),
          Text(
            widget.isHost ? "Questions from Attendees:" : "Event Q&A:",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : questions.isEmpty
                    ? Center(
                        child: Text(
                          widget.isHost
                              ? "No questions yet. Publish one above!"
                              : "No questions have been published yet.",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadQna,
                        child: ListView.builder(
                          itemCount: questions.length,
                          itemBuilder: (context, index) {
                            final question = questions[index];
                            final answers = _getAnswersForQuestion(
                              question.qnaId!,
                            );
                            final answerController = _getAnswerController(
                              question.qnaId!,
                            );

                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Question
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.help_outline,
                                          size: 22,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                question.content ?? "",
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "Asked by ${question.username ?? 'Anonymous'}",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Answers
                                    if (answers.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      const Divider(),
                                      const SizedBox(height: 8),
                                      ...answers.map((answer) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            left: 28,
                                            bottom: 8,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.subdirectory_arrow_right,
                                                size: 18,
                                                color: Colors.green,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      answer.content ?? "",
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      "- ${answer.username ?? 'Anonymous'}",
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ],

                                    // Answer input (for attendees)
                                    if (!widget.isHost) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: answerController,
                                              decoration: const InputDecoration(
                                                hintText: "Your answer...",
                                                border: OutlineInputBorder(),
                                                isDense: true,
                                              ),
                                              maxLines: 2,
                                              enabled: !_isSubmitting,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: _isSubmitting
                                                ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.send,
                                                    size: 20,
                                                  ),
                                            onPressed: _isSubmitting
                                                ? null
                                                : () => _submitAnswer(
                                                      question.qnaId!,
                                                    ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// Helper function to show Q&A dialog
void showQnaDialog(
  BuildContext context,
  String eventId,
  bool isHost,
  String? loggedInUsername,
) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      child: QnaWidget(
        eventId: eventId,
        isHost: isHost,
        loggedInUsername: loggedInUsername,
      ),
    ),
  );
}