import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IridescentLogo { high, medium, low }

typedef IridescentAppearance = ({IridescentLogo logo, double glow});

final iridescentAppearance = ValueNotifier<IridescentAppearance>(
  (logo: IridescentLogo.medium, glow: 0),
);

Future<void> loadIridescentAppearance(SharedPreferences prefs) async {
  final storedLogo = prefs.getString('iridescent_logo');
  final logo = IridescentLogo.values.firstWhere(
    (e) => e.name == storedLogo,
    orElse: () => IridescentLogo.medium,
  );
  final glow = (prefs.getDouble('iridescent_glow') ?? 0)
      .clamp(0.0, 24.0)
      .toDouble();
  iridescentAppearance.value = (logo: logo, glow: glow);
}

Future<void> saveIridescentAppearance(IridescentAppearance value) async {
  iridescentAppearance.value = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('iridescent_logo', value.logo.name);
  await prefs.setDouble('iridescent_glow', value.glow);
}

class IridescentEmblem extends StatelessWidget {
  final double? size;
  const IridescentEmblem({super.key, this.size});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IridescentAppearance>(
      valueListenable: iridescentAppearance,
      builder: (context, appearance, child) {
        final asset = switch (appearance.logo) {
          IridescentLogo.high => 'high.png',
          IridescentLogo.medium => 'logo.png',
          IridescentLogo.low => 'low.png',
        };
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.passthrough,
            children: [
              if (appearance.glow > 0)
                Image.asset(
                  'images/iridescent/$asset',
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                  color: const Color(0x8849C5CC),
                  colorBlendMode: BlendMode.srcIn,
                ),
              Container(
                decoration: BoxDecoration(
                  boxShadow: appearance.glow == 0 ? null : [
                    BoxShadow(
                      color: const Color(0x55713BB5),
                      blurRadius: appearance.glow,
                      spreadRadius: appearance.glow / 5,
                    ),
                  ],
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'images/iridescent/$asset',
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class IridescentAppearanceSettings extends StatelessWidget {
  const IridescentAppearanceSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IridescentAppearance>(
      valueListenable: iridescentAppearance,
      builder: (context, appearance, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(child: IridescentEmblem(size: 112)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Dragonfly design'),
                DropdownButton<IridescentLogo>(
                  isExpanded: true,
                  value: appearance.logo,
                  items: IridescentLogo.values.map((logo) => DropdownMenuItem(
                    value: logo,
                    child: Text(switch (logo) {
                      IridescentLogo.high => 'High detail',
                      IridescentLogo.medium => 'Medium detail',
                      IridescentLogo.low => 'Classic shape',
                    }),
                  )).toList(),
                  onChanged: (logo) {
                    if (logo != null) {
                      saveIridescentAppearance((logo: logo, glow: appearance.glow));
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text('Logo glow: ${appearance.glow.round()}'),
                Slider(
                  min: 0,
                  max: 24,
                  divisions: 12,
                  value: appearance.glow,
                  label: appearance.glow.round().toString(),
                  onChanged: (glow) {
                    iridescentAppearance.value = (logo: appearance.logo, glow: glow);
                  },
                  onChangeEnd: (glow) => saveIridescentAppearance(
                    (logo: iridescentAppearance.value.logo, glow: glow),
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
