import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_model.dart';
import 'management_project.dart';
import 'management_style.dart';
import 'management_transitions.dart';

/// The original Profile: the navy card with photo and stats, the Folders
/// row and the My Team list. Stats are live and count up.
class ManagementProfile extends StatefulWidget {
  const ManagementProfile({super.key});

  @override
  State<ManagementProfile> createState() => _ManagementProfileState();
}

class _ManagementProfileState extends State<ManagementProfile> {
  bool _allFolders = false;
  bool _allTeams = false;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ListView(
      key: const ValueKey('mgmt-profile-scroll'),
      padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 110),
      physics: const BouncingScrollPhysics(),
      children: [
        const MgmtEntrance(
          offset: Offset(0, -10),
          child: SizedBox(
            height: 54,
            child: Center(
              child: Text(
                'Profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MgmtPalette.navy,
                ),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 4, 18, 0),
          child: _ProfileCard(),
        ),
        _SectionHeader(
          title: 'Folders',
          expanded: _allFolders,
          buttonKey: 'mgmt-folders-all',
          delay: 360,
          onTap: () => setState(() => _allFolders = !_allFolders),
        ),
        AnimatedSize(
          duration: MgmtMotion.size(context, MgmtMotion.medium),
          curve: MgmtMotion.emphasized,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: MgmtMotion.of(context, MgmtMotion.medium),
            switchInCurve: const Interval(0.3, 1),
            switchOutCurve: const Interval(0.5, 1),
            child: _allFolders
                ? const _FolderGrid(key: ValueKey('grid'))
                : const _FolderRow(key: ValueKey('row')),
          ),
        ),
        _SectionHeader(
          title: 'My Team',
          expanded: _allTeams,
          buttonKey: 'mgmt-teams-all',
          delay: 460,
          onTap: () => setState(() => _allTeams = !_allTeams),
        ),
        ValueListenableBuilder<List<Project>>(
          valueListenable: MgmtStore.projects,
          builder: (context, projects, _) {
            final teams = [
              for (final id in ['ecommerce', 'ai', 'food'])
                projects.firstWhere((p) => p.id == id),
              if (_allTeams)
                for (final p in projects)
                  if (!['ecommerce', 'ai', 'food'].contains(p.id)) p,
            ];
            return AnimatedSize(
              duration: MgmtMotion.size(context, MgmtMotion.medium),
              curve: MgmtMotion.emphasized,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  for (final (i, p) in teams.indexed)
                    MgmtEntrance(
                      key: ValueKey('team-${p.id}'),
                      delay: Duration(
                        milliseconds: (i < 3 ? 520 : 0) + 70 * (i % 4),
                      ),
                      child: _TeamRow(project: p),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return MgmtEntrance(
      delay: const Duration(milliseconds: 80),
      offset: const Offset(0, 40),
      child: Container(
        key: const ValueKey('mgmt-profile-card'),
        padding: const EdgeInsets.fromLTRB(16, 30, 16, 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: MgmtPalette.deep,
          boxShadow: [
            BoxShadow(
              color: MgmtPalette.deep.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: MgmtMotion.of(
                context,
                const Duration(milliseconds: 900),
              ),
              curve: Curves.easeOutBack,
              builder: (context, t, child) => Transform.scale(
                scale: 0.6 + 0.4 * t,
                child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
              ),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: const Avatar(person: me, size: 100),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              me.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              me.role,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 34),
            ValueListenableBuilder<List<Project>>(
              valueListenable: MgmtStore.projects,
              builder: (context, projects, _) => ValueListenableBuilder(
                valueListenable: MgmtStore.meetings,
                builder: (context, meetings, _) {
                  final tasks = projects.fold<int>(
                    0,
                    (s, p) => s + p.doneCount,
                  );
                  final today = dateOnly(MgmtClock.now());
                  final week = meetings
                      .where(
                        (m) =>
                            !m.start.isBefore(today) &&
                            m.start.isBefore(
                              today.add(const Duration(days: 7)),
                            ),
                      )
                      .length;
                  return Row(
                    children: [
                      _Stat(
                        value: projects.length,
                        label: 'Projects',
                        statKey: 'mgmt-stat-projects',
                      ),
                      _Stat(
                        value: tasks,
                        label: 'Tasks done',
                        statKey: 'mgmt-stat-tasks',
                      ),
                      _Stat(
                        value: week,
                        label: 'Meetings',
                        statKey: 'mgmt-stat-meetings',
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

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.statKey,
  });

  final int value;
  final String label;
  final String statKey;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          CountUp(
            key: ValueKey(statKey),
            value: value.toDouble(),
            format: (v) => '${v.round()}',
            duration: const Duration(milliseconds: 1200),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.expanded,
    required this.buttonKey,
    required this.delay,
    required this.onTap,
  });

  final String title;
  final bool expanded;
  final String buttonKey;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MgmtEntrance(
      delay: Duration(milliseconds: delay),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 10, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: MgmtPalette.deep,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              key: ValueKey(buttonKey),
              onPressed: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              child: AnimatedSwitcher(
                duration: MgmtMotion.of(context, MgmtMotion.quick),
                child: Text(
                  expanded ? 'Show less' : 'See all',
                  key: ValueKey(expanded),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: MgmtPalette.navy,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        physics: const BouncingScrollPhysics(),
        children: [
          for (final (i, f) in folders.indexed)
            MgmtEntrance(
              delay: Duration(milliseconds: 400 + 70 * i),
              offset: const Offset(40, 0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(width: 250, child: _FolderCard(folder: f)),
              ),
            ),
        ],
      ),
    );
  }
}

class _FolderGrid extends StatelessWidget {
  const _FolderGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          for (final (i, f) in folders.indexed)
            MgmtEntrance(
              delay: Duration(milliseconds: 60 * i),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(height: 108, child: _FolderCard(folder: f)),
              ),
            ),
        ],
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final f = folder;
    return MgmtPressable(
      key: ValueKey('mgmt-folder-${f.id}'),
      onTap: () => showFolder(context, f),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: MgmtPalette.tile,
        ),
        child: Row(
          children: [
            const Icon(Icons.folder_rounded, size: 50, color: MgmtPalette.navy),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: MgmtPalette.navy,
                    ),
                  ),
                  Text(
                    '${f.files} files',
                    style: const TextStyle(
                      fontSize: 10,
                      color: MgmtPalette.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AvatarStack(ids: f.team, size: 22, ring: MgmtPalette.tile),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Builder(
        builder: (rowContext) => MgmtPressable(
          key: ValueKey('mgmt-team-${p.id}'),
          scale: 0.98,
          onTap: () => Navigator.of(context).push(
            mgmtFlipRoute(
              ProjectPage(projectId: p.id),
              globalRect(rowContext),
              _TeamCard(project: p),
            ),
          ),
          child: _TeamCard(project: p),
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: MgmtPalette.tile,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: MgmtPalette.tileDeep,
              shape: BoxShape.circle,
            ),
            child: Icon(p.icon, color: MgmtPalette.navy),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: MgmtPalette.navy,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: MgmtMotion.of(context, MgmtMotion.quick),
                  child: Text(
                    p.status,
                    key: ValueKey(p.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: p.complete ? FontWeight.w700 : null,
                      color: p.complete
                          ? MgmtPalette.success
                          : MgmtPalette.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AvatarStack(ids: p.team, size: 24, max: 2, ring: MgmtPalette.tile),
        ],
      ),
    );
  }
}

/// A folder's files in a sheet that rises with its rows dealt in.
Future<void> showFolder(BuildContext context, Folder f) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: MgmtPalette.callBg.withValues(alpha: 0.4),
      builder: (sheet) {
        final pad = MediaQuery.paddingOf(sheet);
        return Container(
          key: const ValueKey('mgmt-folder-sheet'),
          padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(pad.bottom, 16)),
          decoration: const BoxDecoration(
            color: MgmtPalette.page,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: MgmtPalette.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.folder_rounded,
                    size: 34,
                    color: MgmtPalette.navy,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      f.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: MgmtPalette.navy,
                      ),
                    ),
                  ),
                  AvatarStack(ids: f.team, size: 26),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${f.files} files · Recent',
                style: const TextStyle(fontSize: 12, color: MgmtPalette.grey),
              ),
              const SizedBox(height: 10),
              for (final (i, item) in f.items.indexed)
                MgmtEntrance(
                  delay: Duration(milliseconds: 120 + 60 * i),
                  offset: const Offset(0, 14),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MgmtPalette.tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(_fileIcon(item), color: MgmtPalette.navy),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: MgmtPalette.navy,
                            ),
                          ),
                        ),
                        Text(
                          '${2 + i * 3}h ago',
                          style: const TextStyle(
                            fontSize: 11,
                            color: MgmtPalette.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

IconData _fileIcon(String name) {
  final ext = name.split('.').last;
  return switch (ext) {
    'fig' || 'svg' || 'png' => Icons.image_outlined,
    'mp4' => Icons.movie_outlined,
    'pdf' => Icons.picture_as_pdf_outlined,
    'zip' => Icons.folder_zip_outlined,
    _ => Icons.description_outlined,
  };
}
