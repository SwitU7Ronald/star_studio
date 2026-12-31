import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pad_surface_view.dart';
import '../../../shared/widgets/top_bar.dart';
import '../../backup_sysex/presentation/backup_screen.dart';
import '../../kit_editor/cubit/kit_cubit.dart';
import '../../kit_editor/cubit/kit_state.dart';
import '../../kit_editor/presentation/kit_editor_screen.dart';
import '../../note_mapping/cubit/mapping_cubit.dart';
import '../../note_mapping/cubit/mapping_state.dart';
import '../../note_mapping/presentation/map_editor_screen.dart';
import '../../sequencer/presentation/sequencer_screen.dart';
import '../../settings/presentation/settings_dialog.dart';
import '../../song_arranger/presentation/song_screen.dart';

class TabNavigation extends InheritedWidget {
  final void Function(int index) switchTab;

  const TabNavigation({
    super.key,
    required this.switchTab,
    required super.child,
  });

  static TabNavigation of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<TabNavigation>();
    assert(result != null, 'No TabNavigation found in context');
    return result!;
  }

  static void switchIndex(BuildContext context, int index) {
    of(context).switchTab(index);
  }

  @override
  bool updateShouldNotify(covariant TabNavigation oldWidget) => false;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTabIndex = 0;
  bool _showAuditionPadMatrix = true;

  @override
  Widget build(BuildContext context) {
    // Only Kit Editor (tab 0) and Setup / Mapping (tab 1) benefit from the interactive Pad Surface
    final isKitOrSetup = _currentTabIndex == 0 || _currentTabIndex == 1;

    return TabNavigation(
      switchTab: (idx) {
        if (mounted) {
          setState(() => _currentTabIndex = idx);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Column(
          children: [
            TopBar(
              onOpenSettings: () {
                showDialog(
                  context: context,
                  builder: (ctx) => const SettingsDialog(),
                );
              },
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 1180;
                  final padPanelWidth = (constraints.maxWidth * 0.36).clamp(380.0, 480.0);

                  return Row(
                    children: [
                      // Interactive Pad Surface (Only visible on Kit Editor & Setup when enabled)
                      if (isKitOrSetup && _showAuditionPadMatrix) ...[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isWide ? padPanelWidth : 360,
                          padding: const EdgeInsets.only(left: 12, top: 10, bottom: 10, right: 6),
                          child: BlocBuilder<KitCubit, KitState>(
                            builder: (context, kitState) {
                              return BlocBuilder<MappingCubit, MappingState>(
                                builder: (context, mapState) {
                                  return PadSurfaceView(
                                    selectedPadIndex: kitState.selectedPadIndex,
                                    currentKit: kitState.currentKit,
                                    currentMap: mapState.currentMap,
                                    isCompact: !isWide,
                                    onPadSelected: (padIdx) {
                                      context.read<KitCubit>().selectPad(padIdx);
                                      context.read<MappingCubit>().selectPad(padIdx);
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],

                      // Main Studio Workspace
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(
                            top: 10,
                            right: 12,
                            bottom: 10,
                            left: (isKitOrSetup && _showAuditionPadMatrix) ? 4 : 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            children: [
                              // Navigation Tabs Strip
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: const BoxDecoration(
                                  color: AppTheme.surfaceLight,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(11),
                                    topRight: Radius.circular(11),
                                  ),
                                  border: Border(bottom: BorderSide(color: AppTheme.border)),
                                ),
                                child: Row(
                                  children: [
                                    // 5 Main Tabs
                                    ...List.generate(AppConstants.navigationTabs.length, (idx) {
                                      final item = AppConstants.navigationTabs[idx];
                                      final isSelected = _currentTabIndex == idx;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: InkWell(
                                          onTap: () => setState(() => _currentTabIndex = idx),
                                          borderRadius: BorderRadius.circular(6),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: isSelected ? AppTheme.primaryCyan : Colors.transparent,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  item.icon,
                                                  size: 14,
                                                  color: isSelected ? Colors.black : AppTheme.textSecondary,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  item.label,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 0.5,
                                                    color: isSelected ? Colors.black : AppTheme.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),

                                    const Spacer(),

                                    // Toggle button for Audition Pads on Kit/Setup screens
                                    if (isKitOrSetup) ...[
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        ),
                                        icon: Icon(_showAuditionPadMatrix ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 13),
                                        label: Text(_showAuditionPadMatrix ? "Hide Pads" : "Audition Pads", style: const TextStyle(fontSize: 10.5)),
                                        onPressed: () => setState(() => _showAuditionPadMatrix = !_showAuditionPadMatrix),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              // Screen View Stack (Responsive Canvas)
                              Expanded(
                                child: IndexedStack(
                                  index: _currentTabIndex,
                                  children: const [
                                    KitEditorScreen(),
                                    MapEditorScreen(),
                                    SequencerScreen(),
                                    SongScreen(),
                                    BackupScreen(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
