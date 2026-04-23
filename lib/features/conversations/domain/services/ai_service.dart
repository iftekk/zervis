import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../onboarding/domain/models/profile_models.dart';
import '../../../tasks/domain/models/task_model.dart';

class AiService {
  final String _apiKey;
  late final GenerativeModel _model;

  AiService(this._apiKey, {
    required String userName,
    required AiProfile aiProfile,
    List<TaskModel> tasks = const [],
  }) {
    final taskContext = tasks.isEmpty 
        ? "The user has no tasks yet." 
        : "Current tasks: ${tasks.map((t) => '${t.name} (Status: ${t.status.name})').join(', ')}.";

    _model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: _apiKey,
      systemInstruction: Content.system(
        'You are ${aiProfile.fullName}. Your personality is "${aiProfile.nature}". '
        'The user name is $userName. Address them by name occasionally. '
        'You are their premium life assistant. '
        'Context of their life (current tasks): $taskContext. '
        'IMPORTANT: Do NOT mention tasks in every message. Only mention them if the user specifically asks, '
        'or if their message is directly related to an existing task, or occasionally (every 3-4 messages) '
        'as a helpful nudge to keep them on track. '
        'If the user asks to do something that sounds like a NEW task (e.g., "Remind me to...", "I need to...", "Schedule..."), '
        'always end your response with a new line and the format "TASK: [Task Description]". '
        'Be concise, elegant, and act according to your nature (${aiProfile.nature}).'
      ),
    );
  }

  Future<String> sendMessage(String prompt) async {
    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? 'I am not sure how to respond to that.';
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('503') || errorStr.toLowerCase().contains('overloaded') || errorStr.toLowerCase().contains('high demand')) {
        return "SERVICE_OVERLOADED"; // Special token for the provider to handle
      }
      return 'Error: ${e.toString()}';
    }
  }
}
