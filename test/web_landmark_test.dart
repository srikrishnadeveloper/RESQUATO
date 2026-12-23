import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('web shell places the Flutter host inside a main landmark', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains("document.createElement('main')"));
    expect(html, contains("main.id = 'app-main'"));
    expect(html, contains("document.querySelector('flutter-view')"));
    expect(html, contains('main.appendChild(host)'));
    expect(html, contains('landmarkObserver.observe(document.body'));
  });

  test('web shell hides only zero-sized autofill helper artifacts', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('scanAutofillArtifacts'));
    expect(html, contains('form[id^="flt-af-"] input'));
    expect(html, contains('rect.width === 0 || rect.height === 0'));
    expect(html, contains("input.setAttribute('aria-hidden', 'true')"));
    expect(html, contains("input.setAttribute('tabindex', '-1')"));
    expect(
      html,
      contains("input.removeAttribute('data-resq-autofill-artifact')"),
    );
    expect(html, contains("attributeFilter: ['style', 'class']"));
    expect(html, isNot(contains("input.type === 'submit'")));
  });
}
