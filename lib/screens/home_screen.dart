import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auto_click_provider.dart';
import '../services/mouse_service.dart';
import '../models/click_config.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/time_picker_input.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bgAnimController;
  Timer? _positionPickerTimer;

  @override
  void initState() {
    super.initState();
    _bgAnimController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgAnimController.dispose();
    _positionPickerTimer?.cancel();
    super.dispose();
  }

  void _startPickingPosition(AutoClickProvider provider) {
    provider.togglePickingPosition();
    if (provider.isPickingPosition) {
      _positionPickerTimer = Timer.periodic(const Duration(milliseconds: 50), (
        _,
      ) {
        if (mounted) setState(() {});
      });
    } else {
      _positionPickerTimer?.cancel();
    }
  }

  void _capturePosition(AutoClickProvider provider) {
    provider.pickCurrentPosition();
    _positionPickerTimer?.cancel();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AutoClickProvider>(
      builder: (context, provider, _) {
        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.f6): () {
              if (provider.isRunning) {
                provider.stop();
              } else {
                provider.start();
              }
            },
            const SingleActivator(LogicalKeyboardKey.f7): () {
              provider.stop();
            },
            const SingleActivator(LogicalKeyboardKey.f2): () {
              if (provider.isPickingPosition) {
                _capturePosition(provider);
              } else {
                _startPickingPosition(provider);
              }
            },
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              body: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.backgroundGradient,
                ),
                child: Stack(
                  children: [
                    // Animated background orbs
                    ..._buildBackgroundOrbs(),
                    // Main content
                    _buildMainContent(provider),
                    // Countdown overlay
                    if (provider.state == AutoClickState.countdown)
                      _buildCountdownOverlay(provider),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildBackgroundOrbs() {
    return [
      AnimatedBuilder(
        animation: _bgAnimController,
        builder: (context, _) {
          return Positioned(
            top: -100 + _bgAnimController.value * 50,
            right: -80 + _bgAnimController.value * 30,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentBlue.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          );
        },
      ),
      AnimatedBuilder(
        animation: _bgAnimController,
        builder: (context, _) {
          return Positioned(
            bottom: -120 + _bgAnimController.value * 40,
            left: -60 + _bgAnimController.value * 20,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentPurple.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ];
  }

  Widget _buildMainContent(AutoClickProvider provider) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;
          final isVeryWide = constraints.maxWidth > 1100;
          final padding = isWide ? 24.0 : 16.0;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(provider),
                const SizedBox(height: 16),
                _buildStatusBar(provider),
                const SizedBox(height: 16),
                _buildStatsRow(provider, isWide),
                const SizedBox(height: 16),
                if (isVeryWide)
                  // 3-column layout for very wide screens
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              _buildPositionCard(provider),
                              const SizedBox(height: 16),
                              _buildClickOptionsCard(provider),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(flex: 3, child: _buildTimingCard(provider)),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: _buildControlCard(provider)),
                      ],
                    ),
                  )
                else if (isWide)
                // 2-column layout
                ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPositionCard(provider)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTimingCard(provider)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildClickOptionsCard(provider)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildControlCard(provider)),
                      ],
                    ),
                  ),
                ] else
                // Single column for narrow screens
                ...[
                  _buildPositionCard(provider),
                  const SizedBox(height: 12),
                  _buildTimingCard(provider),
                  const SizedBox(height: 12),
                  _buildClickOptionsCard(provider),
                  const SizedBox(height: 12),
                  _buildControlCard(provider),
                ],
                const SizedBox(height: 16),
                _buildShortcutsInfo(),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(AutoClickProvider provider) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentBlue.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.mouse, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Auto Clicker',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Precision clicking automation',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        // Status indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: provider.isRunning
                ? AppTheme.accentGreen.withValues(alpha: 0.15)
                : AppTheme.textMuted.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: provider.isRunning
                  ? AppTheme.accentGreen.withValues(alpha: 0.4)
                  : AppTheme.textMuted.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PulsingDot(
                color: provider.isRunning
                    ? AppTheme.accentGreen
                    : AppTheme.textMuted,
                size: 8,
              ),
              const SizedBox(width: 6),
              Text(
                provider.isRunning ? 'ACTIVE' : 'IDLE',
                style: TextStyle(
                  color: provider.isRunning
                      ? AppTheme.accentGreen
                      : AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBar(AutoClickProvider provider) {
    if (!provider.isRunning && provider.state != AutoClickState.countdown) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentBlue.withValues(alpha: 0.15),
            AppTheme.accentCyan.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.play_circle_fill,
            color: AppTheme.accentCyan,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Running • ${provider.clickCount} clicks • ${_formatDuration(provider.elapsedTime)}',
              style: const TextStyle(
                color: AppTheme.accentCyan,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (provider.config.totalClicks > 0)
            Text(
              '${provider.clickCount}/${provider.config.totalClicks}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(AutoClickProvider provider, bool isWide) {
    final statCards = [
      StatCard(
        label: 'CLICKS',
        value: '${provider.clickCount}',
        icon: Icons.touch_app,
        color: AppTheme.accentCyan,
      ),
      StatCard(
        label: 'ELAPSED',
        value: _formatDuration(provider.elapsedTime),
        icon: Icons.timer,
        color: AppTheme.accentBlue,
      ),
      StatCard(
        label: 'POSITION',
        value: '${provider.config.x.toInt()}, ${provider.config.y.toInt()}',
        icon: Icons.gps_fixed,
        color: AppTheme.accentPurple,
      ),
      StatCard(
        label: 'INTERVAL',
        value: '${provider.config.intervalMs}ms',
        icon: Icons.speed,
        color: AppTheme.accentOrange,
      ),
    ];

    if (isWide) {
      return Row(
        children:
            statCards
                .expand(
                  (card) => [Expanded(child: card), const SizedBox(width: 10)],
                )
                .toList()
              ..removeLast(),
      );
    } else {
      // 2x2 grid for narrow screens
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: statCards[0]),
              const SizedBox(width: 10),
              Expanded(child: statCards[1]),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: statCards[2]),
              const SizedBox(width: 10),
              Expanded(child: statCards[3]),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildPositionCard(AutoClickProvider provider) {
    final currentPos = MouseService.getCursorPosition();

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.gps_fixed,
                  color: AppTheme.accentPurple,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Click Position',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Coordinates display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryDark.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'X',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${provider.config.x.toInt()}',
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: AppTheme.dividerColor),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'Y',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${provider.config.y.toInt()}',
                          style: const TextStyle(
                            color: AppTheme.accentCyan,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Current cursor position
          if (provider.isPickingPosition)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppTheme.accentOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.accentOrange.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const PulsingDot(color: AppTheme.accentOrange, size: 6),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${currentPos.$1.toInt()}, ${currentPos.$2.toInt()} — F2 capture',
                      style: const TextStyle(
                        color: AppTheme.accentOrange,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          // Pick position button
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: provider.isPickingPosition ? 'Capture (F2)' : 'Pick (F2)',
              icon: provider.isPickingPosition
                  ? Icons.check_circle
                  : Icons.my_location,
              gradient: provider.isPickingPosition
                  ? AppTheme.successGradient
                  : const LinearGradient(
                      colors: [AppTheme.accentPurple, Color(0xFF9C27B0)],
                    ),
              height: 40,
              fontSize: 13,
              onPressed: provider.isRunning
                  ? null
                  : () {
                      if (provider.isPickingPosition) {
                        _capturePosition(provider);
                      } else {
                        _startPickingPosition(provider);
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimingCard(AutoClickProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.timer,
                  color: AppTheme.accentOrange,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Timing Settings',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          NumberInputField(
            label: 'CLICK INTERVAL',
            suffix: 'ms',
            value: provider.config.intervalMs,
            min: 10,
            max: 60000,
            icon: Icons.speed,
            onChanged: provider.isRunning ? (_) {} : provider.setInterval,
          ),
          const SizedBox(height: 12),
          NumberInputField(
            label: 'TOTAL CLICKS (0 = ∞)',
            value: provider.config.totalClicks,
            min: 0,
            max: 999999,
            icon: Icons.repeat,
            onChanged: provider.isRunning ? (_) {} : provider.setTotalClicks,
          ),
          const SizedBox(height: 12),
          TimePickerInput(
            label: 'DELAY BEFORE START',
            icon: Icons.hourglass_top,
            valueMs: provider.config.delayBeforeStartMs,
            enabled: !provider.isRunning,
            onChanged: provider.setDelayBeforeStart,
          ),
          const SizedBox(height: 12),
          TimePickerInput(
            label: 'AUTO STOP AFTER (0 = ∞)',
            icon: Icons.stop_circle_outlined,
            valueMs: provider.config.autoStopAfterMs,
            enabled: !provider.isRunning,
            onChanged: provider.setAutoStopAfter,
          ),
        ],
      ),
    );
  }

  Widget _buildClickOptionsCard(AutoClickProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings,
                  color: AppTheme.accentBlue,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Click Options',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'MOUSE BUTTON',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildOptionChip(
                'Left',
                Icons.mouse,
                provider.config.mouseButton == 'left',
                provider.isRunning
                    ? null
                    : () => provider.setMouseButton('left'),
              ),
              const SizedBox(width: 6),
              _buildOptionChip(
                'Right',
                Icons.mouse,
                provider.config.mouseButton == 'right',
                provider.isRunning
                    ? null
                    : () => provider.setMouseButton('right'),
              ),
              const SizedBox(width: 6),
              _buildOptionChip(
                'Middle',
                Icons.mouse,
                provider.config.mouseButton == 'middle',
                provider.isRunning
                    ? null
                    : () => provider.setMouseButton('middle'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'CLICK TYPE',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildOptionChip(
                'Single',
                Icons.touch_app,
                provider.config.clickType == 'single',
                provider.isRunning
                    ? null
                    : () => provider.setClickType('single'),
              ),
              const SizedBox(width: 6),
              _buildOptionChip(
                'Double',
                Icons.double_arrow,
                provider.config.clickType == 'double',
                provider.isRunning
                    ? null
                    : () => provider.setClickType('double'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionChip(
    String label,
    IconData icon,
    bool selected,
    VoidCallback? onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.accentBlue.withValues(alpha: 0.2)
                : AppTheme.primaryDark.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppTheme.accentBlue.withValues(alpha: 0.5)
                  : AppTheme.glassBorder,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? AppTheme.accentBlue : AppTheme.textMuted,
                size: 16,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppTheme.accentBlue : AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlCard(AutoClickProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: AppTheme.accentGreen,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Controls',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Main action button
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              label: provider.isRunning ? 'Stop (F6)' : 'Start (F6)',
              icon: provider.isRunning ? Icons.stop : Icons.play_arrow,
              gradient: provider.isRunning
                  ? AppTheme.dangerGradient
                  : AppTheme.successGradient,
              height: 50,
              fontSize: 15,
              onPressed: () {
                if (provider.isRunning) {
                  provider.stop();
                } else {
                  provider.start();
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          if (provider.isRunning)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: GradientButton(
                  label: 'Force Stop (F7)',
                  icon: Icons.power_settings_new,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF424242), Color(0xFF616161)],
                  ),
                  height: 40,
                  fontSize: 13,
                  onPressed: () => provider.stop(),
                ),
              ),
            ),
          // Quick interval presets
          const Text(
            'QUICK INTERVAL',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildPresetChip('50ms', 50, provider),
              _buildPresetChip('100ms', 100, provider),
              _buildPresetChip('250ms', 250, provider),
              _buildPresetChip('500ms', 500, provider),
              _buildPresetChip('1s', 1000, provider),
              _buildPresetChip('2s', 2000, provider),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, int ms, AutoClickProvider provider) {
    final isSelected = provider.config.intervalMs == ms;
    return GestureDetector(
      onTap: provider.isRunning ? null : () => provider.setInterval(ms),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentCyan.withValues(alpha: 0.2)
              : AppTheme.primaryDark.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? AppTheme.accentCyan.withValues(alpha: 0.5)
                : AppTheme.glassBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.accentCyan : AppTheme.textMuted,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutsInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.glassWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 16,
        runSpacing: 8,
        children: [
          _buildShortcutItem('F6', 'Start/Stop'),
          _buildShortcutItem('F7', 'Force Stop'),
          _buildShortcutItem('F2', 'Pick Position'),
        ],
      ),
    );
  }

  Widget _buildShortcutItem(String key, String description) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: AppTheme.accentBlue.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            key,
            style: const TextStyle(
              color: AppTheme.accentBlue,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          description,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildCountdownOverlay(AutoClickProvider provider) {
    final parts = TimeParts.fromMs(provider.countdownRemainingMs);
    final totalSec = parts.seconds + parts.minutes * 60 + parts.hours * 3600;
    final displayTime = provider.countdownRemainingMs >= 1000
        ? '$totalSec.${(parts.milliseconds ~/ 100)}'
        : '0.${(provider.countdownRemainingMs ~/ 100)}';

    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Starting in',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 18,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                displayTime,
                style: const TextStyle(
                  color: AppTheme.accentCyan,
                  fontSize: 72,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${provider.countdownRemainingMs} ms',
              style: TextStyle(
                color: AppTheme.textMuted.withValues(alpha: 0.7),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Cancel',
              icon: Icons.close,
              gradient: AppTheme.dangerGradient,
              onPressed: () => provider.stop(),
            ),
          ],
        ),
      ),
    );
  }
}
