import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_icons.dart';

/// Admin sidebar navigation item model
class AdminNavItem {
  final String label;
  final IconData icon;
  final String route;
  final String? badge;

  AdminNavItem({
    required this.label,
    required this.icon,
    required this.route,
    this.badge,
  });
}

/// Admin Sidebar Navigation Widget
class AdminSidebar extends StatelessWidget {
  final List<AdminNavItem> items;
  final String currentRoute;
  final Function(String) onItemTap;
  final bool isCollapsed;
  final VoidCallback onCollapseToggle;
  final String userName;
  final String userEmail;
  final VoidCallback onLogout;

  const AdminSidebar({
    super.key,
    required this.items,
    required this.currentRoute,
    required this.onItemTap,
    required this.isCollapsed,
    required this.onCollapseToggle,
    required this.userName,
    required this.userEmail,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      return _buildMobileSidebar(context);
    }

    return _buildDesktopSidebar(context);
  }

  Widget _buildDesktopSidebar(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: isCollapsed ? 80 : 260,
      color: AppColors.surface,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isCollapsed) ...[
                  Text(
                    'Hotel Admin',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                  ),
                ] else ...[
                  const Icon(
                    AppIcons.dashboard,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ],
                IconButton(
                  icon: Icon(
                    isCollapsed ? AppIcons.expand : AppIcons.collapse,
                    size: 18,
                  ),
                  onPressed: onCollapseToggle,
                  tooltip: isCollapsed ? 'Expand' : 'Collapse',
                ),
              ],
            ),
          ),
          const Divider(
            height: 1,
            color: AppColors.neutral200,
          ),
          // User Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(height: 12),
                  Text(
                    userName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const Divider(
            height: 1,
            color: AppColors.neutral200,
          ),
          const SizedBox(height: 8),
          // Navigation Items
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 8 : 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isActive = currentRoute == item.route;

                return Tooltip(
                  message: isCollapsed ? item.label : '',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: _buildNavItem(
                      item,
                      isActive,
                      isCollapsed,
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(
            height: 1,
            color: AppColors.neutral200,
          ),
          // Logout Button
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: isCollapsed
                  ? IconButton(
                      icon: const Icon(Icons.logout, color: AppColors.error),
                      tooltip: 'Logout',
                      onPressed: onLogout,
                    )
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onLogout,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileSidebar(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  userEmail,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isActive = currentRoute == item.route;

                return _buildMobileNavItem(item, isActive, context);
              },
            ),
          ),
          const Divider(
            height: 1,
            color: AppColors.neutral200,
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout'),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    AdminNavItem item,
    bool isActive,
    bool isCollapsed,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isActive ? AppColors.primaryLight.withOpacity(0.1) : Colors.transparent,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onItemTap(item.route),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  size: 24,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        color: isActive ? AppColors.primary : AppColors.textPrimary,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (item.badge != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileNavItem(
    AdminNavItem item,
    bool isActive,
    BuildContext context,
  ) {
    return Container(
      color: isActive ? AppColors.primaryLight.withOpacity(0.1) : Colors.transparent,
      child: ListTile(
        leading: Icon(
          item.icon,
          color: isActive ? AppColors.primary : AppColors.textSecondary,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        trailing: item.badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        onTap: () {
          onItemTap(item.route);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
