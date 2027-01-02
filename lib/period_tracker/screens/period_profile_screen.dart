import 'package:material_ui/material_ui.dart';
import '../../state/pawket_profile_store.dart';
import '../period_store.dart';
import '../period_theme.dart';

class PeriodProfileScreen extends StatelessWidget {
  const PeriodProfileScreen({
    super.key,
    required this.store,
    this.profileStore,
    required this.onBackToHub,
  });

  final PeriodStore store;
  final PawketProfileStore? profileStore;
  final VoidCallback onBackToHub;

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: store.userName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: PeriodColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Your name',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            color: PeriodColors.ink,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter your name',
            filled: true,
            fillColor: PeriodColors.trackGray.withValues(alpha: 0.45),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: PeriodColors.berryPink,
              foregroundColor: PeriodColors.white,
              elevation: 0,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      if (profileStore != null) {
        await profileStore!.setUserName(result);
      }
      await store.setUserName(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ranges = store.periodRanges;
    final totalLoggedDays = store.periodDates.length;
    final displayName = profileStore?.userName ?? store.userName;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text(
            'Mochi · Profile',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 16),

          // Profile header card.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PeriodColors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: PeriodColors.ink.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: PeriodColors.berryPinkTint,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    'assets/mochi/mochi-calendar.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: PeriodColors.ink,
                        ),
                      ),
                      Text(
                        '${ranges.length} ${ranges.length == 1 ? 'cycle' : 'cycles'} · $totalLoggedDays period ${totalLoggedDays == 1 ? 'day' : 'days'} logged',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          color: PeriodColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editName(context),
                  tooltip: 'Edit name',
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: PeriodColors.berryPink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Cycle settings card.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PeriodColors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: PeriodColors.ink.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cycle Preferences',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PeriodColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                _StepperRow(
                  label: 'Average cycle length',
                  valueText: '${store.averageCycleLength} days',
                  onMinus: () => store.setCycleSettings(
                    averageCycleLength: store.averageCycleLength - 1,
                  ),
                  onPlus: () => store.setCycleSettings(
                    averageCycleLength: store.averageCycleLength + 1,
                  ),
                ),
                const Divider(height: 24, color: PeriodColors.trackGray),
                _StepperRow(
                  label: 'Typical period length',
                  valueText: '${store.defaultPeriodLength} days',
                  onMinus: () => store.setCycleSettings(
                    defaultPeriodLength: store.defaultPeriodLength - 1,
                  ),
                  onPlus: () => store.setCycleSettings(
                    defaultPeriodLength: store.defaultPeriodLength + 1,
                  ),
                ),
                const Divider(height: 24, color: PeriodColors.trackGray),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Show fertility window',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PeriodColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Highlight fertile days on calendar',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12.5,
                        color: PeriodColors.mutedInk,
                      ),
                    ),
                    activeThumbColor: PeriodColors.berryPink,
                    value: store.planningPregnancy,
                    onChanged: store.setPlanningPregnancy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Back to Super App Hub button.
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBackToHub,
              style: ElevatedButton.styleFrom(
                backgroundColor: PeriodColors.white,
                foregroundColor: PeriodColors.ink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(
                Icons.grid_view_rounded,
                color: PeriodColors.berryPink,
              ),
              label: const Text(
                'Back to Pawket',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String valueText;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: PeriodColors.ink,
            ),
          ),
        ),
        _MiniIconButton(icon: Icons.remove_rounded, onTap: onMinus),
        SizedBox(
          width: 72,
          child: Text(
            valueText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: PeriodColors.berryPink,
            ),
          ),
        ),
        _MiniIconButton(icon: Icons.add_rounded, onTap: onPlus),
      ],
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: PeriodColors.berryPinkTint,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: PeriodColors.berryPink),
      ),
    );
  }
}
