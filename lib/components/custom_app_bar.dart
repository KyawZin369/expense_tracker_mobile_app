import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

// Add constant for consistent app bar height
class AppBarConstants {
  static const double defaultHeight = 70.0;
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? userName;
  final bool showGreeting;
  final bool showNotifications;
  final bool showProfile;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final double height;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  const CustomAppBar({
    super.key,
    this.title,
    this.userName,
    this.showGreeting = true,
    this.showNotifications = true,
    this.showProfile = true,
    this.onNotificationTap,
    this.onProfileTap,
    this.height = AppBarConstants.defaultHeight,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: _buildContent(context),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    // If we have a simple title and center it
    if (title != null && !showGreeting && centerTitle) {
      return Row(
        children: [
          if (leading != null) leading!,
          Expanded(
            child: Center(
              child: Text(
                title!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (actions != null) ...actions!,
        ],
      );
    }

    // Default layout with greeting and actions
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left side - Greeting or Title
        Expanded(child: _buildLeftContent()),
        // Right side - Actions
        _buildRightActions(context),
      ],
    );
  }

  Widget _buildLeftContent() {
    if (showGreeting && userName != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _getGreeting(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            userName!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    } else if (title != null) {
      return Text(
        title!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildRightActions(BuildContext context) {
    List<Widget> actionWidgets = [];

    // Add custom actions first
    if (actions != null) {
      actionWidgets.addAll(actions!);
    }

    // Add notification button
    if (showNotifications) {
      actionWidgets.add(
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 24,
            ),
            onPressed:
                onNotificationTap ?? () => _defaultNotificationAction(context),
          ),
        ),
      );
    }

    // Add profile button
    if (showProfile) {
      if (actionWidgets.isNotEmpty) {
        actionWidgets.add(const SizedBox(width: 8));
      }
      actionWidgets.add(
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Colors.white,
              size: 24,
            ),
            onPressed: onProfileTap ?? () => _defaultProfileAction(context),
          ),
        ),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: actionWidgets);
  }

  String _getGreeting() {
    final now = DateTime.now();
    final hour = now.hour;

    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 18) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  void _defaultNotificationAction(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _defaultProfileAction(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

// Specialized app bar variants for common use cases

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final double height;
  final bool showBackButton;
  final Widget? leading;

  const DashboardAppBar({
    super.key,
    required this.userName,
    this.onNotificationTap,
    this.onProfileTap,
    this.height = AppBarConstants.defaultHeight,
    this.showBackButton = false,
    this.leading,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      userName: userName,
      showGreeting: true,
      showNotifications: true,
      showProfile: true,
      onNotificationTap: onNotificationTap,
      onProfileTap: onProfileTap,
      height: height,
      leading:
          leading ??
          (showBackButton
              ? Container(
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                )
              : null),
    );
  }
}

class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final double height;

  const SimpleAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.actions,
    this.height = AppBarConstants.defaultHeight,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      title: title,
      centerTitle: true,
      showGreeting: false,
      showNotifications: false,
      showProfile: false,
      actions: actions,
      height: height,
      leading: showBackButton
          ? Container(
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
    );
  }
}
