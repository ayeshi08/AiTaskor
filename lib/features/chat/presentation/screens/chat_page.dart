import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../tasks/presentation/screens/tasks_page.dart';
import '../../application/chat_viewmodel.dart';
import '../widget/app_drawer.dart';
import '../widget/chat_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatViewModelProvider);
    final vm = ref.read(chatViewModelProvider.notifier);
    final theme = Theme.of(context);

    final screenWidth = MediaQuery.of(context).size.width;
    final iconSize = screenWidth * 0.07;
    final inputFontSize = screenWidth * 0.04;
    final hintFontSize = screenWidth * 0.035;
    final padding = screenWidth * 0.03;

    // Scroll to bottom whenever messages change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    return Scaffold(
     // resizeToAvoidBottomInset: false, // default is true, can also try false if jump persists

      key: _scaffoldKey,
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.menu,
            color: theme.brightness == Brightness.dark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
            size: iconSize,
          ),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          "GenTasker AI",
          style: theme.textTheme.displayMedium
              ?.copyWith(fontSize: screenWidth * 0.05),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 1,
        iconTheme: IconThemeData(color: AppColors.textPrimaryLight, size: iconSize),
        actions: [
          IconButton(
            icon: Icon(
              Icons.list_alt,
              color: theme.brightness == Brightness.dark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
              size: iconSize,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TasksPage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Messages list
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(padding),
                reverse: true,
                itemCount: state.messages.length,
                itemBuilder: (context, index) {
                  final msg = state.messages[state.messages.length - 1 - index];
                  return ChatBubble(message: msg);
                },
              ),
            ),

            // Input bar
            Container(
              padding: EdgeInsets.only(
                left: padding,
                right: padding,
                top: padding * 0.5,
                bottom: 8, // 👈 tiny gap above keyboard
              ),
              color: theme.scaffoldBackgroundColor,
              child: Row(
                children: [
                  // Mic button
                  IconButton(
                    icon: Icon(
                      state.isListening ? Icons.mic : Icons.mic_none,
                      color: state.isListening
                          ? Colors.red
                          : theme.brightness == Brightness.dark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      size: iconSize,
                    ),
                    onPressed: () {
                      if (state.isListening) {
                        vm.stopListening();
                      } else {
                        vm.startListening();
                      }
                    },
                  ),

                  // Image button
                  IconButton(
                    icon: Icon(
                      Icons.image,
                      color: theme.brightness == Brightness.dark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      size: iconSize,
                    ),
                    onPressed: vm.pickAndSendImage,
                  ),

                  // Text input
                  Expanded(
                    child: TextField(
                      controller: vm.textController,
                      minLines: 1,
                      maxLines: 5,
                      style: AppTextStyles.featureTitle.copyWith(
                        fontSize: inputFontSize,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                      decoration: InputDecoration(
                        hintText: "Ask me anything...",
                        hintStyle: AppTextStyles.featureSubtitle.copyWith(
                          fontSize: hintFontSize,
                          color: theme.brightness == Brightness.dark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        filled: true,
                        fillColor: theme.brightness == Brightness.dark
                            ? AppColors.cardDark
                            : AppColors.cardLight,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(screenWidth * 0.05),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: padding,
                          vertical: padding * 0.6,
                        ),
                      ),
                    ),
                  ),

                  // Send button
                  IconButton(
                    icon: Icon(Icons.send, color: AppColors.primary, size: iconSize),
                    onPressed: state.isLoading
                        ? null
                        : () async {
                      final input = vm.textController.text.trim();
                      if (input.isEmpty) return;

                      // 1️⃣ Send message FIRST (never blocked)
                      await vm.sendMessage();
                      //externalInput: input

                      // 2️⃣ Then try auto task save (non-blocking)
                      await vm.tryAutoSaveTask(input);
                    },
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
