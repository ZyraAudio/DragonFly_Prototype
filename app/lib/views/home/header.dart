part of 'page.dart';

PhosphorIconData _getIconOfBannerVisibility(BannerVisibility visibility) =>
    switch (visibility) {
      .always => PhosphorIconsLight.caretDown,
      .never => PhosphorIconsLight.caretUp,
      .onlyOnUpdates => PhosphorIconsLight.caretRight,
    };

String _getLocalizedNameOfBannerVisibility(
  BuildContext context,
  BannerVisibility visibility,
) => switch (visibility) {
  .always => AppLocalizations.of(context).always,
  .never => AppLocalizations.of(context).never,
  .onlyOnUpdates => AppLocalizations.of(context).onlyOnUpdates,
};

Widget _getBannerVisibilityWidget(
  BuildContext context,
  ButterflySettings settings,
) {
  return MenuAnchor(
    builder: defaultMenuButton(
      tooltip: AppLocalizations.of(context).visibility,
      icon: PhosphorIcon(_getIconOfBannerVisibility(settings.bannerVisibility)),
    ),
    menuChildren: BannerVisibility.values
        .map(
          (e) => MenuItemButton(
            leadingIcon: Icon(_getIconOfBannerVisibility(e)),
            onPressed: () {
              context.read<SettingsCubit>().changeBannerVisibility(e);
            },
            child: Text(_getLocalizedNameOfBannerVisibility(context, e)),
          ),
        )
        .toList(),
  );
}

class _HeaderHomeView extends StatefulWidget {
  final bool hasNewerVersion, isDesktop, showBanner;
  const _HeaderHomeView({
    this.hasNewerVersion = false,
    required this.isDesktop,
    required this.showBanner,
  });

  @override
  State<_HeaderHomeView> createState() => _HeaderHomeViewState();
}

class _HeaderHomeViewState extends State<_HeaderHomeView>
    with TickerProviderStateMixin {
  late final AnimationController _expandController;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: widget.showBanner ? 1 : 0,
    );
    _animation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.fastOutSlowIn,
    );
  }

  @override
  void didUpdateWidget(_HeaderHomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showBanner) {
      _expandController.forward(
        from: oldWidget.isDesktop != widget.isDesktop ? 0 : null,
      );
    } else {
      _expandController.reverse();
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = Row(
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      children: [
        TextButton.icon(
          onPressed: () => openHelp(['intro']),
          icon: const PhosphorIcon(PhosphorIconsLight.bookOpen),
          label: Text(AppLocalizations.of(context).documentation),
        ),
        IconButton(
          onPressed: () => openSettings(context),
          icon: const PhosphorIcon(PhosphorIconsLight.gear),
          tooltip: AppLocalizations.of(context).settings,
        ),
        _getBannerVisibilityWidget(
          context,
          context.read<SettingsCubit>().state,
        ),
      ],
    );
    final card = Material(
      color: const Color(0xFF08060D),
      elevation: 2,
      shape: iridescentSurfaceShape(context, 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final branding = Row(
              children: [
                const IridescentEmblem(size: 104),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'images/iridescent/wordmark.webp',
                        width: 270,
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                        semanticLabel: 'Iridescent',
                      ),
                      const Text(
                        'A space for your thoughts.',
                        style: TextStyle(color: Color(0xFFE6DFEB)),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '$applicationVersionName - Unofficial prototype based on Linwood Butterfly',
                        style: TextStyle(
                          color: Color(0xFFBDB3C8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            final create = FilledButton.icon(
              onPressed: () async {
                final pattern = Theme.of(context).brightness == Brightness.dark
                    ? PatternTemplate.plainDark
                    : PatternTemplate.plain;
                final template = await DocumentDefaults.createTemplate(
                  backgrounds: [Background.texture(texture: pattern.create())],
                );
                if (!context.mounted) return;
                await openNewDocument(
                  context,
                  false,
                  template: template,
                  autoSave: false,
                  remote: '',
                );
              },
              icon: const Icon(PhosphorIconsLight.plus),
              label: const Text('New canvas'),
            );
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [branding, const SizedBox(height: 16), create],
              );
            }
            return Row(
              children: [
                Expanded(child: branding),
                const SizedBox(width: 16),
                create,
              ],
            );
          },
        ),
      ),
    );
    final child = widget.isDesktop
        ? Row(
            crossAxisAlignment: .center,
            children: [
              Expanded(child: card),
              const SizedBox(width: 32),
              actions,
            ],
          )
        : Column(
            crossAxisAlignment: .stretch,
            children: [card, const SizedBox(height: 32), actions],
          );
    return SizeTransition(
      sizeFactor: _animation,
      child: Column(
        children: [
          const SizedBox(height: 24),
          child,
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
