import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../tasks/domain/models/task.dart';
import '../../application/chat_viewmodel.dart';
import '../../domain/models/chat_message.dart';

class ChatBubble extends ConsumerWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(chatViewModelProvider.notifier);

    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message text
            if (message.text != null && message.text!.isNotEmpty)
              Text(
                message.text!,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 16,
                ),
              ),

            // Image
            if (message.imageFile != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Image.file(
                  message.imageFile!,
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),

            // Speaker button for AI messages
            // if (!isUser && (message.text != null && message.text!.isNotEmpty))
            //   Align(
            //     alignment: Alignment.centerRight,
            //     child: IconButton(
            //       icon: const Icon(Icons.volume_up, size: 22),
            //       color: Colors.black87,
            //       onPressed: () {
            //         vm.speakText(message.text!);
            //       },
            //     ),
            //   ),
            // Inside ChatBubble widget
            if (!isUser)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 22),
                    color: Colors.black87,
                    onPressed: () {
                      vm.speakText(message.text);
                    },
                  ),
                  // IconButton(
                  //   icon: const Icon(Icons.add_task, size: 22),
                  //   color: Colors.green,
                  //   onPressed: () async {
                  //     if (message.text == null || message.text!.isEmpty) {
                  //       ScaffoldMessenger.of(context).showSnackBar(
                  //         const SnackBar(content: Text("Nothing to save")),
                  //       );
                  //       return;
                  //     }
                  //
                  //     final task = Task()
                  //       ..title = message.text!
                  //       ..description = "Saved manually"
                  //       ..source = "manual";
                  //
                  //     await vm.taskRepo.saveTask(task);
                  //
                  //     ScaffoldMessenger.of(context).showSnackBar(
                  //       const SnackBar(content: Text("Task saved successfully")),
                  //     );
                  //   },
                  // ),

                  IconButton(
                    icon: const Icon(Icons.add_task),
                    color: Colors.green,
                    onPressed: () async {
                      final text = message.text?.trim() ?? "";

                      // 1️⃣ Empty text
                      if (text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Nothing to save")),
                        );
                        return;
                      }

                      // 2️⃣ No date or time → reject
                      if (!vm.hasValidDayOrDate(text)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please provide date or time for the task"),
                          ),
                        );
                        return;
                      }

                      // 3️⃣ SAVE TASK
                      await vm.tryManualSaveTask(context, text);


                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Task saved successfully")),
                      );
                    },
                  ),




                ],
              ),

          ],
        ),
      ),
    );
  }
}
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../application/chat_viewmodel.dart';
// import '../../domain/models/chat_message.dart';
//
// class ChatBubble extends ConsumerWidget {
//   final ChatMessage message;
//
//   const ChatBubble({super.key, required this.message});
//
//   // -------------------------------------------------------
//   // 🔎 Detect if AI message looks like a TASK
//   // -------------------------------------------------------
//   bool isTaskMessage(String text) {
//     final taskKeywords = [
//       "remind",
//       "task",
//       "to-do",
//       "todo",
//       "buy",
//       "pay",
//       "finish",
//       "complete",
//       "call",
//       "schedule",
//       "appointment",
//       "meeting",
//       "deadline",
//       "tomorrow",
//       "today",
//       "next week",
//       "create task",
//     ];
//
//     final lower = text.toLowerCase();
//     return taskKeywords.any((k) => lower.contains(k));
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final vm = ref.read(chatViewModelProvider.notifier);
//     final isUser = message.isUser;
//
//     return Align(
//       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 6),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: isUser ? Colors.blue : Colors.grey.shade200,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//
//             // ---------------------------
//             // TEXT MESSAGE
//             // ---------------------------
//             if (message.text != null && message.text!.isNotEmpty)
//               Text(
//                 message.text!,
//                 style: TextStyle(
//                   color: isUser ? Colors.white : Colors.black87,
//                   fontSize: 16,
//                 ),
//               ),
//
//             // ---------------------------
//             // IMAGE MESSAGE
//             // ---------------------------
//             if (message.imageFile != null)
//               Padding(
//                 padding: const EdgeInsets.only(top: 6),
//                 child: Image.file(
//                   message.imageFile!,
//                   width: 200,
//                   height: 200,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//
//             // ---------------------------
//             // AI SPEAKER + TASK BUTTONS
//             // ---------------------------
//             if (!isUser && message.text != null && message.text!.isNotEmpty)
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // SPEAKER (TTS)
//                   IconButton(
//                     icon: const Icon(Icons.volume_up, size: 22),
//                     color: Colors.black87,
//                     onPressed: () {
//                       vm.speakText(message.text!);
//                     },
//                   ),
//
//                   // TASK BUTTON (only if message LOOKS like a task)
//                   if (isTaskMessage(message.text!))
//                     IconButton(
//                       icon: const Icon(Icons.add_task, size: 22),
//                       color: Colors.green,
//                       onPressed: () {
//                         vm.createTaskFromText(message.text!);
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text("Task created from AI message!"),
//                           ),
//                         );
//                       },
//                     ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
