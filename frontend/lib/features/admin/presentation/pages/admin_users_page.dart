import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/admin_service.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final _service = sl<AdminService>();
  final _searchCtrl = TextEditingController();
  String _roleFilter = '';
  List _users = [];
  int _page = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _loading = true;
  String? _error;

  static const _roles = [
    ('', 'All', Icons.people_outlined),
    ('customer', 'Customer', Icons.person_outlined),
    ('admin', 'Admin', Icons.admin_panel_settings_outlined),
    ('manager', 'Manager', Icons.manage_accounts_outlined),
    ('super_admin', 'Super Admin', Icons.shield_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) _page = 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getUsers(
        page: _page,
        search: _searchCtrl.text,
        role: _roleFilter,
      );
      final data = res['data'] as List? ?? [];
      final meta = res['meta'] as Map? ?? {};
      setState(() {
        _users = reset ? data : [..._users, ...data];
        _lastPage = meta['last_page'] as int? ?? 1;
        _total = meta['total'] as int? ?? _users.length;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleActive(String id, bool isActive, String name) async {
    try {
      await _service.toggleUserActive(id);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActive
                  ? '"$name" has been deactivated'
                  : '"$name" is now active',
            ),
            backgroundColor: isActive ? AppColors.error : AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static String _roleLabel(String role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      case 'manager':
        return 'Manager';
      default:
        return 'Customer';
    }
  }

  void _showDetail(Map<String, dynamic> u) {
    final isActive = u['is_active'] == true;
    final isVerified = u['is_verified'] == true;
    final role = u['role'] as String? ?? 'customer';
    final name = u['full_name'] as String? ?? '?';
    final email = u['email'] as String? ?? '';
    final phone = u['phone'] as String?;
    final avatarUrl = u['avatar'] as String?;
    final id = u['id'] as String;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: scrollCtrl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Drag handle ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // ── Profile header ───────────────────────────────────
                _ProfileHeader(
                  name: name,
                  role: role,
                  email: email,
                  phone: phone,
                  avatarUrl: avatarUrl,
                ),

                // ── Badges ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _RoleBadge(role),
                      _StatusBadge(isActive),
                      _VerifiedBadge(isVerified),
                    ],
                  ),
                ),

                const Divider(color: AppColors.border, height: 1),

                // ── Info rows ────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    20,
                    24,
                    MediaQuery.viewInsetsOf(ctx).bottom + 36,
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.badge_outlined,
                        label: 'Role',
                        value: _roleLabel(role),
                      ),
                      _InfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: email,
                      ),
                      if (phone != null && phone.isNotEmpty)
                        _InfoRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: phone,
                        ),
                      _InfoRow(
                        icon: isVerified
                            ? Icons.verified_user_outlined
                            : Icons.gpp_maybe_outlined,
                        label: 'Email Verified',
                        value: isVerified ? 'Verified' : 'Not Verified',
                      ),
                      _InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Joined',
                        value: u['created_at'] != null
                            ? (u['created_at'] as String).substring(0, 10)
                            : '—',
                      ),
                      const SizedBox(height: 16),

                      // Action button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _toggleActive(id, isActive, name);
                          },
                          icon: Icon(
                            isActive ? Icons.block : Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: Text(
                            isActive ? 'Deactivate User' : 'Activate User',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isActive
                                ? AppColors.error
                                : AppColors.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // -- Header / Filters ----------------------------------
        Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats strip
              if (!_loading || _total > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$_total ${_total == 1 ? 'user' : 'users'}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

              // Search bar
              TextField(
                controller: _searchCtrl,
                style: AppTextStyles.body2,
                decoration: InputDecoration(
                  hintText: 'Search by name, email, phone�',
                  hintStyle: AppTextStyles.caption.copyWith(
                    color: AppColors.textHint,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                            _load();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.gold,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _load(),
              ),
              const SizedBox(height: 12),

              // Role filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _roles.map((r) {
                    final selected = _roleFilter == r.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _roleFilter = r.$1);
                          _load();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.gold
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? AppColors.gold
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                r.$3,
                                size: 13,
                                color: selected
                                    ? AppColors.textDark
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                r.$2,
                                style: AppTextStyles.caption.copyWith(
                                  color: selected
                                      ? AppColors.textDark
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),

        // -- User List -----------------------------------------
        Expanded(
          child: _loading && _users.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                )
              : _error != null
              ? _ErrorView(error: _error!, onRetry: _load)
              : _users.isEmpty
              ? _EmptyView(role: _roleFilter)
              : RefreshIndicator(
                  onRefresh: () => _load(),
                  color: AppColors.gold,
                  backgroundColor: AppColors.surface,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: _users.length + (_page < _lastPage ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      if (i == _users.length) {
                        return _LoadMoreButton(
                          loading: _loading,
                          onTap: () {
                            _page++;
                            _load(reset: false);
                          },
                        );
                      }
                      final u = _users[i] as Map<String, dynamic>;
                      return _UserCard(
                        user: u,
                        onTap: () => _showDetail(u),
                        onToggle: () => _toggleActive(
                          u['id'] as String,
                          u['is_active'] == true,
                          u['full_name'] as String? ?? '',
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

// --- User Card ----------------------------------------------------------------

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _UserCard({
    required this.user,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = user['is_active'] == true;
    final role = user['role'] as String? ?? 'customer';
    final name = user['full_name'] as String? ?? '?';
    final email = user['email'] as String? ?? '';
    final phone = user['phone'] as String?;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            // ── tappable info area (avatar + text + chevron) ────────────
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                    child: Row(
                      children: [
                        _UserAvatar(
                          name: name,
                          role: role,
                          radius: 26,
                          avatarUrl: user['avatar'] as String?,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: AppTextStyles.body2.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isActive
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (phone != null && phone.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                Text(
                                  phone,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textHint,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  _RoleBadge(role),
                                  const SizedBox(width: 6),
                                  _StatusBadge(isActive),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // ── toggle switch (separate touch area, outside InkWell) ────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Switch(
                value: isActive,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.success,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Profile Header -----------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String role;
  final String email;
  final String? phone;
  final String? avatarUrl;

  const _ProfileHeader({
    required this.name,
    required this.role,
    required this.email,
    this.phone,
    this.avatarUrl,
  });

  Color get _accentColor {
    switch (role) {
      case 'super_admin':
        return const Color(0xFFD4AF37);
      case 'admin':
        return const Color(0xFFA78BFA);
      case 'manager':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF22C55E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withOpacity(0.18),
            accent.withOpacity(0.04),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Column(
        children: [
          // Large avatar with ring
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accent, width: 2.5),
            ),
            child: _UserAvatar(
              name: name,
              role: role,
              radius: 44,
              avatarUrl: avatarUrl,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (phone != null && phone!.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              phone!,
              style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// --- Avatar -------------------------------------------------------------------

class _UserAvatar extends StatelessWidget {
  final String name;
  final String role;
  final double radius;
  final String? avatarUrl;

  const _UserAvatar({
    required this.name,
    required this.role,
    this.radius = 24,
    this.avatarUrl,
  });

  Color get _bg {
    switch (role) {
      case 'super_admin':
        return const Color(0xFFD4AF37).withOpacity(0.18);
      case 'admin':
        return const Color(0xFF7C3AED).withOpacity(0.18);
      case 'manager':
        return const Color(0xFF3B82F6).withOpacity(0.18);
      default:
        return const Color(0xFF22C55E).withOpacity(0.15);
    }
  }

  Color get _fg {
    switch (role) {
      case 'super_admin':
        return const Color(0xFFD4AF37);
      case 'admin':
        return const Color(0xFFA78BFA);
      case 'manager':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF22C55E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = (avatarUrl != null && avatarUrl!.isNotEmpty) ? avatarUrl : null;
    if (url != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _bg,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: url,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            placeholder: (_, __) => Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: _fg,
                fontSize: radius * 0.65,
                fontWeight: FontWeight.w700,
              ),
            ),
            errorWidget: (_, __, ___) => Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: _fg,
                fontSize: radius * 0.65,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _bg,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: _fg,
          fontSize: radius * 0.65,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// --- Role Badge ---------------------------------------------------------------

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge(this.role);

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (role) {
      case 'super_admin':
        color = AppColors.gold;
        label = 'Super Admin';
      case 'admin':
        color = const Color(0xFFA78BFA);
        label = 'Admin';
      case 'manager':
        color = AppColors.info;
        label = 'Manager';
      default:
        color = AppColors.textHint;
        label = 'Customer';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// --- Status Badge -------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  const _StatusBadge(this.isActive);

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.success : AppColors.error;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          isActive ? 'Active' : 'Inactive',
          style: AppTextStyles.caption.copyWith(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// --- Verified Badge -----------------------------------------------------------

class _VerifiedBadge extends StatelessWidget {
  final bool isVerified;
  const _VerifiedBadge(this.isVerified);

  @override
  Widget build(BuildContext context) {
    final color = isVerified ? AppColors.info : AppColors.textHint;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isVerified ? Icons.verified_outlined : Icons.gpp_maybe_outlined,
          size: 12,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          isVerified ? 'Verified' : 'Unverified',
          style: AppTextStyles.caption.copyWith(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// --- Info Row -----------------------------------------------------------------

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Empty View ---------------------------------------------------------------

class _EmptyView extends StatelessWidget {
  final String role;
  const _EmptyView({required this.role});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              size: 40,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            role.isEmpty
                ? 'No users found'
                : 'No ${role.replaceAll('_', ' ')} users',
            style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your search or filters',
            style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

// --- Error View ---------------------------------------------------------------

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: AppTextStyles.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.textDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Load More Button ---------------------------------------------------------

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;
  const _LoadMoreButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.gold,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.expand_more_rounded,
                        size: 18,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Load More',
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
