import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/brand.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.form, this.register = false});

  final Widget form;
  final bool register;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final panel = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 46 : 24,
        vertical: wide ? 48 : 26,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (register)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Kembali ke login'),
              ),
            ),
          Text(
            register ? 'Buat akun baru' : 'Selamat datang!',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: wide ? 31 : 27,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            register
                ? 'Daftar untuk mulai mencatat keuanganmu.'
                : 'Masuk untuk melihat keuanganmu.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 26),
          AutofillGroup(child: form),
        ],
      ),
    );
    final cover = LakeScene(
      child: Padding(
        padding: EdgeInsets.all(wide ? 40 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FittedBox(child: MoneyMateLogo(inverse: true)),
            if (wide) ...[
              const SizedBox(height: 36),
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Atur uang saku,\nnikmati kuliahmu.',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                    height: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (wide) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1040),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  color: theme.colorScheme.surface,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x19163178),
                      blurRadius: 54,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: cover),
                      Expanded(child: Center(child: panel)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final top = MediaQuery.paddingOf(context).top;
    final height = MediaQuery.sizeOf(context).height;
    final sceneHeight = register
        ? 0.0
        : (height * .36).clamp(194.0, 350.0) + top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: !register || theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Stack(
            children: [
              if (!register)
                SizedBox(
                  height: sceneHeight,
                  width: double.infinity,
                  child: ColoredBox(
                    color: const Color(0xff1c43bc),
                    child: Padding(
                      padding: EdgeInsets.only(top: top),
                      child: cover,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  top: register ? top : sceneHeight - 28,
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: panel,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
