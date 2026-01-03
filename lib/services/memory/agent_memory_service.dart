// import 'package:isar_agent_memory/isar_agent_memory.dart';
// import 'package:isar/isar.dart';
//
// class AgentMemoryService {
//   final MemoryGraph memoryGraph;
//
//   AgentMemoryService(this.memoryGraph);
//
//   static Future<AgentMemoryService> initialize(String openAIKey) async {
//     final memory = MemoryGraph(
//       isar: await Isar.open([MemoryNodeSchema, MemoryEdgeSchema]),
//       embeddingAdapter: OpenAIEmbeddingAdapter(
//         openAI: OpenAI(apiKey: openAIKey),
//       ),
//       distanceThreshold: 0.4, // adjust as needed
//     );
//
//     return AgentMemoryService(memory);
//   }
//
//   Future<void> remember(String text) async {
//     await memoryGraph.storeNode(text);
//   }
//
//   Future<List<MemoryNode>> recall(String query, {int topK = 5}) async {
//     return await memoryGraph.search(query, topK: topK);
//   }
// }
