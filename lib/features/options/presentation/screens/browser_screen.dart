import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/browser_tab_model.dart';
import '../providers/browser_provider.dart';

class BrowserScreen extends ConsumerStatefulWidget {
  const BrowserScreen({super.key});

  @override
  ConsumerState<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends ConsumerState<BrowserScreen> {
  // Store controllers so they persist across tab switches
  final Map<String, WebViewController> _controllers = {};
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _syncUrlController(String url) {
    if (_urlController.text != url) {
      _urlController.text = url;
    }
  }

  WebViewController _getOrCreateController(BrowserTabModel tab) {
    if (_controllers.containsKey(tab.id)) {
      return _controllers[tab.id]!;
    }

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            ref.read(browserProvider.notifier).updateTabUrl(tab.id, url);
          },
          onPageFinished: (String url) async {
            if (_controllers.containsKey(tab.id)) {
               final title = await _controllers[tab.id]!.getTitle();
               if (title != null && title.isNotEmpty) {
                 ref.read(browserProvider.notifier).updateTabTitle(tab.id, title);
               }
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_ensureValidUrl(tab.url)));

    _controllers[tab.id] = controller;
    return controller;
  }

  String _ensureValidUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    // Simple check, if it has a space it's probably a search query
    if (url.contains(' ') || !url.contains('.')) {
      return 'https://www.google.com/search?q=${Uri.encodeComponent(url)}';
    }
    return 'https://$url';
  }

  void _loadUrl(String activeTabId) {
    final url = _urlController.text.trim();
    if (url.isNotEmpty && _controllers.containsKey(activeTabId)) {
      final validUrl = _ensureValidUrl(url);
      _controllers[activeTabId]!.loadRequest(Uri.parse(validUrl));
      ref.read(browserProvider.notifier).updateTabUrl(activeTabId, validUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    final browserState = ref.watch(browserProvider);
    final activeTab = browserState.tabs.firstWhere(
      (t) => t.id == browserState.activeTabId,
      orElse: () => browserState.tabs.first,
    );

    // Keep url controller in sync with active tab, but don't overwrite user typing
    // Wait until build is done to avoid state modification during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only sync if the text field is not actively focused/edited.
      // A more robust way is to sync when tab changes, but this works for basic flow.
      if (!FocusScope.of(context).hasFocus) {
         _syncUrlController(activeTab.url);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Back Button, Title, Tabs Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Zervis Browser',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Tab Count Button
                  GestureDetector(
                    onTap: () => _showTabManager(context, browserState),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentPurple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accentPurple.withOpacity(0.3)),
                      ),
                      child: Text(
                        '${browserState.tabs.length}',
                        style: const TextStyle(
                          color: AppColors.accentPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // URL Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16162E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(Icons.search, color: AppColors.textTertiary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _urlController,
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                              decoration: const InputDecoration(
                                hintText: 'Search or type URL',
                                hintStyle: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _loadUrl(activeTab.id),
                            ),
                          ),
                          // Clear button
                          if (_urlController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close, color: AppColors.textTertiary, size: 16),
                              onPressed: () {
                                _urlController.clear();
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Go / Reload Button
                  GestureDetector(
                    onTap: () {
                       FocusScope.of(context).unfocus();
                       _loadUrl(activeTab.id);
                    },
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: AppColors.accentPurple,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // WebViews (using IndexedStack to keep state)
            Expanded(
              child: IndexedStack(
                index: browserState.tabs.indexWhere((t) => t.id == browserState.activeTabId),
                children: browserState.tabs.map((tab) {
                  return WebViewWidget(controller: _getOrCreateController(tab));
                }).toList(),
              ),
            ),
            
            // Bottom Toolbar
            Container(
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFF16162E),
                border: Border(top: BorderSide(color: Colors.white10)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                    onPressed: () async {
                      if (_controllers.containsKey(activeTab.id)) {
                        if (await _controllers[activeTab.id]!.canGoBack()) {
                          _controllers[activeTab.id]!.goBack();
                        }
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                    onPressed: () async {
                      if (_controllers.containsKey(activeTab.id)) {
                        if (await _controllers[activeTab.id]!.canGoForward()) {
                          _controllers[activeTab.id]!.goForward();
                        }
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
                    onPressed: () {
                      if (_controllers.containsKey(activeTab.id)) {
                        _controllers[activeTab.id]!.reload();
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.home_outlined, color: Colors.white, size: 24),
                    onPressed: () {
                      if (_controllers.containsKey(activeTab.id)) {
                        _controllers[activeTab.id]!.loadRequest(Uri.parse('https://google.com'));
                        ref.read(browserProvider.notifier).updateTabUrl(activeTab.id, 'https://google.com');
                      }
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

  void _showTabManager(BuildContext context, BrowserState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Color(0xFF0D0D24),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tabs (${state.tabs.length})',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () {
                        ref.read(browserProvider.notifier).addTab();
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accentPurple,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('New Tab', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Tab List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.tabs.length,
                  itemBuilder: (context, index) {
                    final tab = state.tabs[index];
                    final isActive = tab.id == state.activeTabId;

                    return GestureDetector(
                      onTap: () {
                        ref.read(browserProvider.notifier).setActiveTab(tab.id);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.accentPurple.withOpacity(0.15) : const Color(0xFF16162E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isActive ? AppColors.accentPurple : Colors.white10,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tab.title,
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tab.url,
                                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                ref.read(browserProvider.notifier).closeTab(tab.id);
                                if (state.tabs.length == 1) {
                                  Navigator.pop(ctx); // Close if it was the last tab
                                } else {
                                  // Rebuild the modal content
                                  // For a bottom sheet, relying on the provider ref works if it's a Consumer
                                  // but since we are inside a builder, we can pop and push or let Riverpod rebuild
                                  // if we extract it to a widget. Let's just pop for simplicity if they close active.
                                  if (isActive) Navigator.pop(ctx);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.close, color: Colors.red, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
