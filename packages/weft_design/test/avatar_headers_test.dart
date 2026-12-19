import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weft_design/weft_design.dart';

void main() {
  const homeserver =
      'https://matrix.example.org/_matrix/client/v1/media/thumbnail/s/m';
  const external = 'https://cdn.example.org/avatar.png';

  ImageHeaders resolver(List<String> asked) => (url) {
    asked.add(url);
    return url.startsWith('https://matrix.example.org/')
        ? const {'authorization': 'Bearer tok'}
        : null;
  };

  Future<void> pump(WidgetTester tester, String url, ImageHeaders headers) =>
      tester.pumpWidget(
        MaterialApp(
          theme: WeftTheme.build(),
          home: Center(
            child: WeftAvatar(
              label: 'Anna Maven',
              imageUrl: url,
              imageHeaders: headers,
            ),
          ),
        ),
      );

  NetworkImage networkImage(WidgetTester tester) {
    final image = tester.widget<Image>(find.byType(Image));
    return (image.image as ResizeImage).imageProvider as NetworkImage;
  }

  testWidgets('headers are resolved for the avatar URL', (tester) async {
    final asked = <String>[];
    final headers = resolver(asked);

    await pump(tester, homeserver, headers);
    expect(asked, [homeserver]);
    expect(networkImage(tester).headers, {'authorization': 'Bearer tok'});

    await tester.pumpWidget(const SizedBox.shrink());
    asked.clear();

    await pump(tester, external, headers);
    expect(asked, [external]);
    expect(networkImage(tester).headers, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('inline and local pictures do not call the resolver', () {
    final asked = <String>[];
    final headers = resolver(asked);

    expect(weftImageHeaders(headers, 'data:image/png;base64,AA=='), isNull);
    expect(weftImageHeaders(headers, 'file:///tmp/contact.png'), isNull);
    expect(weftImageHeaders(headers, null), isNull);
    expect(asked, isEmpty);

    expect(weftImageHeaders(headers, homeserver), {
      'authorization': 'Bearer tok',
    });
    expect(asked, [homeserver]);
  });
}
