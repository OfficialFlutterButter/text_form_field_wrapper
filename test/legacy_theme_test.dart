import 'dart:math' as math;

// These tests build apps from the deprecated library on purpose.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:text_form_field_wrapper/text_form_field_wrapper.dart';

/// The `material_ui` fallback used when no theme is above the wrapper. These
/// are also what 2.0.0 painted in every legacy app.
const Color _fallbackBorder = Color(0xFF79747E);
const Color _fallbackFill = Color(0xFFE6E0E9);

void main() {
  group('legacy package:flutter/material.dart theme', () {
    testWidgets('dark Material 3 gives dark fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _legacyApp(legacy.ThemeData.dark(useMaterial3: true)),
      );
      final _Painted legacyPainted = _paint(tester);

      expect(legacyPainted.border, const Color(0xFF938F99));
      expect(legacyPainted.fill, const Color(0xFF36343B));
      expect(legacyPainted.fill, isNot(_fallbackFill));
      _expectContrast(
        legacyPainted,
        legacy.Theme.of(tester.element(find.byType(legacy.Scaffold)))
            .scaffoldBackgroundColor,
      );

      await tester.pumpWidget(
        _modernApp(mui.ThemeData.dark(useMaterial3: true)),
      );
      expect(_paint(tester), legacyPainted);
    });

    testWidgets('seeded light Material 3 gives tinted fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _legacyApp(
          legacy.ThemeData(
            useMaterial3: true,
            colorSchemeSeed: legacy.Colors.green,
          ),
        ),
      );
      final _Painted legacyPainted = _paint(tester);

      expect(legacyPainted.border, isNot(_fallbackBorder));
      expect(legacyPainted.fill, isNot(_fallbackFill));
      _expectContrast(
        legacyPainted,
        legacy.Theme.of(tester.element(find.byType(legacy.Scaffold)))
            .scaffoldBackgroundColor,
      );

      await tester.pumpWidget(
        _modernApp(
          mui.ThemeData(useMaterial3: true, colorSchemeSeed: mui.Colors.green),
        ),
      );
      expect(_paint(tester), legacyPainted);
    });

    testWidgets('light Material 2 matches the same theme in material_ui', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _legacyApp(
          legacy.ThemeData(
            useMaterial3: false,
            primarySwatch: legacy.Colors.blue,
          ),
        ),
      );
      final _Painted legacyPainted = _paint(tester);
      _expectContrast(
        legacyPainted,
        legacy.Theme.of(tester.element(find.byType(legacy.Scaffold)))
            .scaffoldBackgroundColor,
      );

      await tester.pumpWidget(
        _modernApp(
          mui.ThemeData(useMaterial3: false, primarySwatch: mui.Colors.blue),
        ),
      );
      expect(_paint(tester), legacyPainted);
    });

    testWidgets('follows a change of the legacy theme', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _legacyApp(legacy.ThemeData.light(useMaterial3: true)),
      );
      final _Painted light = _paint(tester);

      await tester.pumpWidget(
        _legacyApp(legacy.ThemeData.dark(useMaterial3: true)),
      );
      await tester.pumpAndSettle();
      final _Painted dark = _paint(tester);

      expect(dark, isNot(light));
      expect(dark.fill, const Color(0xFF36343B));
    });

    testWidgets('error text uses the legacy error color', (
      WidgetTester tester,
    ) async {
      final legacy.ThemeData theme = legacy.ThemeData.dark(useMaterial3: true);
      await tester.pumpWidget(_legacyApp(theme, errorText: 'Required'));

      expect(
        tester.widget<Text>(find.text('Required')).style?.color,
        theme.colorScheme.error,
      );
      expect(_paint(tester).border, theme.colorScheme.error);
    });

    testWidgets('explicit colors win over the legacy theme', (
      WidgetTester tester,
    ) async {
      const Color border = Color(0xFFFF0000);
      const Color focused = Color(0xFF00FF00);
      const Color fill = Color(0xFFFFFF00);
      const Color shadow = Color(0xFF0000FF);

      await tester.pumpWidget(
        legacy.MaterialApp(
          theme: legacy.ThemeData.dark(useMaterial3: true),
          home: legacy.Scaffold(
            body: TextFormFieldWrapper(
              borderColor: border,
              borderFocusedColor: focused,
              fillColor: fill,
              shadowColor: shadow,
              formField: legacy.TextFormField(
                decoration: const legacy.InputDecoration(
                  border: legacy.InputBorder.none,
                ),
              ),
            ),
          ),
        ),
      );

      final Finder wrapper = find.byType(TextFormFieldWrapper);
      expect(_outer(tester, wrapper).color, border);
      expect(_inner(tester, wrapper).color, fill);
      expect(
        _outer(tester, wrapper).boxShadow!.single.color,
        shadow.withValues(alpha: 0.5),
      );

      await tester.tap(find.byType(legacy.TextFormField));
      await tester.pump();
      expect(_outer(tester, wrapper).color, focused);
    });
  });

  group('material_ui theme', () {
    testWidgets('dark Material 3 keeps the 2.0.0 colors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _modernApp(mui.ThemeData.dark(useMaterial3: true)),
      );
      final _Painted painted = _paint(tester);
      expect(painted.border, const Color(0xFF938F99));
      expect(painted.fill, const Color(0xFF36343B));
    });

    testWidgets('wins when a legacy theme is also above the wrapper', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        mui.MaterialApp(
          theme: mui.ThemeData.dark(useMaterial3: true),
          home: mui.Scaffold(
            body: legacy.Theme(
              data: legacy.ThemeData.light(useMaterial3: true),
              child: TextFormFieldWrapper(formField: _formField()),
            ),
          ),
        ),
      );
      final _Painted painted = _paint(tester);
      expect(painted.border, const Color(0xFF938F99));
      expect(painted.fill, const Color(0xFF36343B));
    });

    testWidgets('a legacy theme below material_ui does not win', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        legacy.Theme(
          data: legacy.ThemeData.dark(useMaterial3: true),
          child: mui.Theme(
            data: mui.ThemeData.light(useMaterial3: true),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextFormFieldWrapper(formField: _formField()),
            ),
          ),
        ),
      );
      final _Painted painted = _paint(tester);
      expect(painted.fill, isNot(const Color(0xFF36343B)));
    });

    testWidgets('explicit colors win over the theme and the extension', (
      WidgetTester tester,
    ) async {
      const Color border = Color(0xFFFF0000);
      const Color fill = Color(0xFFFFFF00);

      await tester.pumpWidget(
        mui.MaterialApp(
          theme: mui.ThemeData(
            useMaterial3: true,
            extensions: const <mui.ThemeExtension<dynamic>>[
              TextFormFieldWrapperTheme(
                borderColor: Color(0xFF800080),
                fillColor: Color(0xFFFFC0CB),
              ),
            ],
          ),
          home: mui.Scaffold(
            body: TextFormFieldWrapper(
              borderColor: border,
              fillColor: fill,
              formField: _formField(),
            ),
          ),
        ),
      );
      final _Painted painted = _paint(tester);
      expect(painted.border, border);
      expect(painted.fill, fill);
    });
  });

  testWidgets('with no theme above, the material_ui default is used', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextFormFieldWrapper(formField: _formField()),
      ),
    );
    final _Painted painted = _paint(tester);
    expect(painted.border, _fallbackBorder);
    expect(painted.fill, _fallbackFill);
  });
}

Widget _legacyApp(legacy.ThemeData theme, {String? errorText}) {
  return legacy.MaterialApp(
    theme: theme,
    home: legacy.Scaffold(
      body: TextFormFieldWrapper(errorText: errorText, formField: _formField()),
    ),
  );
}

Widget _modernApp(mui.ThemeData theme) {
  return mui.MaterialApp(
    theme: theme,
    home: mui.Scaffold(body: TextFormFieldWrapper(formField: _formField())),
  );
}

/// A field that needs no Material ancestor, so it works in either library.
FormField<String> _formField() {
  return FormField<String>(
    builder: (FormFieldState<String> state) {
      return const SizedBox(height: 24);
    },
  );
}

class _Painted {
  const _Painted(this.border, this.fill);

  final Color border;
  final Color fill;

  @override
  bool operator ==(Object other) =>
      other is _Painted && other.border == border && other.fill == fill;

  @override
  int get hashCode => Object.hash(border, fill);

  @override
  String toString() => 'border=$border fill=$fill';
}

_Painted _paint(WidgetTester tester) {
  final Finder wrapper = find.byType(TextFormFieldWrapper);
  return _Painted(
    _outer(tester, wrapper).color!,
    _inner(tester, wrapper).color!,
  );
}

void _expectContrast(_Painted painted, Color scaffold) {
  expect(
    _ratio(painted.border, painted.fill),
    greaterThanOrEqualTo(3),
    reason: '$painted scaffold=$scaffold',
  );
  expect(
    _ratio(painted.border, scaffold),
    greaterThanOrEqualTo(3),
    reason: '$painted scaffold=$scaffold',
  );
}

List<Container> _containers(WidgetTester tester, Finder wrapper) {
  final List<Container> containers = <Container>[];
  void walk(Element child) {
    final Widget widget = child.widget;
    if (widget is FormField) {
      return;
    }
    if (widget is Container) {
      containers.add(widget);
    }
    child.visitChildren(walk);
  }

  tester.element(wrapper).visitChildren(walk);
  return containers;
}

BoxDecoration _outer(WidgetTester tester, Finder wrapper) =>
    _containers(tester, wrapper).first.decoration! as BoxDecoration;

BoxDecoration _inner(WidgetTester tester, Finder wrapper) =>
    _containers(tester, wrapper).last.decoration! as BoxDecoration;

double _ratio(Color a, Color b) {
  final double lighter = math.max(a.computeLuminance(), b.computeLuminance());
  final double darker = math.min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}
