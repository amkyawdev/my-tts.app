import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/auto_avatar.dart';
import '../../core/widgets/layout.dart';
import '../../data/models/user_profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  Gender _gender = Gender.unspecified;
  int _avatar = 0;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final profile = AppScope.of(context).profile;
    _name.text = profile.name;
    _email.text = profile.email;
    _phone.text = profile.phone;
    _gender = profile.gender;
    _avatar = profile.avatarIndex;
    _loaded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final app = AppScope.of(context);
    await app.saveProfile(
      UserProfile(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        gender: _gender,
        avatarIndex: _avatar,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.l10n.t('profile.saved'))));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    return PageBody(
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Profile'),
          const SizedBox(height: 10),
          Text(l.t('profile.title'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.t('profile.subtitle'), style: TextStyle(color: context.muted)),
          const SizedBox(height: 24),
          SectionCard(
            title: l.t('profile.avatar'),
            trailing: Text(l.t('profile.autoAvatar'), style: Theme.of(context).textTheme.bodySmall),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AvatarRow(
                  label: l.t('profile.boy'),
                  range: List.generate(15, (i) => i),
                  selected: _avatar,
                  onSelect: (i) => setState(() => _avatar = i),
                ),
                const SizedBox(height: 16),
                _AvatarRow(
                  label: l.t('profile.girl'),
                  range: List.generate(15, (i) => i + 15),
                  selected: _avatar,
                  onSelect: (i) => setState(() => _avatar = i),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: l.t('profile.title'),
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: l.t('profile.name'),
                    prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l.t('profile.email'),
                    prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l.t('profile.phone'),
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerLeft, child: FieldLabel(l.t('profile.gender'))),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<Gender>(
                    segments: [
                      ButtonSegment(value: Gender.male, label: Text(l.t('profile.male'))),
                      ButtonSegment(value: Gender.female, label: Text(l.t('profile.female'))),
                      ButtonSegment(value: Gender.unspecified, label: Text(l.t('profile.unspecified'))),
                    ],
                    selected: {_gender},
                    showSelectedIcon: false,
                    onSelectionChanged: (value) => setState(() => _gender = value.first),
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(l.t('profile.save')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow({
    required this.label,
    required this.range,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final List<int> range;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final index in range)
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onSelect(index),
                child: AutoAvatar(index: index, size: 48, selected: index == selected),
              ),
          ],
        ),
      ],
    );
  }
}
