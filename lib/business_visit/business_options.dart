import 'package:flutter/material.dart';

import 'business_ui.dart';

/// Dropdown option lists shared by Business Visit screens.
class BusinessOptions {
  BusinessOptions._();

  static const callingResponse = [
    'Did not pick the call',
    'Number was not reachable',
    'Number was switched off',
    'Any other',
  ];

  static const totalFloor = [
    'Only ground floor',
    'Ground to 1st floor',
    'Ground to 2nd floor',
    'Ground to 3rd floor',
    'Ground to 4th floor',
    'Any other',
  ];

  static const officeFloor = [
    'Ground Floor',
    '1st Floor',
    '2nd Floor',
    '3rd Floor',
    '4th Floor',
    'Any other',
  ];

  static const locality = [
    'Commercial',
    'Resi cum commercial',
    'Industrial',
    'Any other',
  ];

  static const idCard = [
    'Shown ID card',
    'Not Shown ID card',
    'Any other',
  ];

  static const employeesSeen = [
    'Self / None seen',
    '1 to 2',
    '3 to 5',
    '6 to 10',
    '10+',
    'Any other',
  ];

  static const setupActivity = ['Average', 'Good', 'Low', 'Temporary'];

  static const nameBoard = [
    'Seen by same name',
    'Not seen by same name',
    'Any other',
  ];
}

/// Tenure of working: "<n> Years" / "<n> Months" / free text.
class BusinessTenureField extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const BusinessTenureField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<BusinessTenureField> createState() => _BusinessTenureFieldState();
}

class _BusinessTenureFieldState extends State<BusinessTenureField> {
  static const _units = ['Years', 'Months', 'Any other'];
  final _ctrl = TextEditingController();
  String _unit = 'Years';

  @override
  void initState() {
    super.initState();
    final v = widget.value.trim();
    final m = RegExp(r'^(\d+(?:\.\d+)?)\s+(Years|Months)$').firstMatch(v);
    if (m != null) {
      _ctrl.text = m.group(1)!;
      _unit = m.group(2)!;
    } else if (v.isNotEmpty) {
      _ctrl.text = v;
      _unit = 'Any other';
    }
  }

  void _emit() {
    final t = _ctrl.text.trim();
    widget.onChanged(t.isEmpty ? '' : (_unit == 'Any other' ? t : '$t $_unit'));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isOther = _unit == 'Any other';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            keyboardType: isOther ? TextInputType.text : TextInputType.number,
            onChanged: (_) => _emit(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
            decoration: businessInputDecoration(
              context,
              'Tenure of Working',
              icon: Icons.schedule_rounded,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in _units)
                ChoiceChip(
                  label: Text(u),
                  selected: _unit == u,
                  showCheckmark: false,
                  selectedColor: scheme.primary.withValues(alpha: 0.12),
                  backgroundColor: scheme.surface,
                  side: BorderSide(
                    color: _unit == u ? scheme.primary : scheme.outlineVariant,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _unit == u ? scheme.primary : scheme.onSurface,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (_) {
                    setState(() => _unit = u);
                    _emit();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}