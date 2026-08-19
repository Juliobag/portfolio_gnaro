import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_gnaro/utils/portfolio_image.dart';

void main() {
  test('supports Firestore data URL images', () {
    final image = PortfolioImage.provider('data:image/jpeg;base64,/9j/');
    expect(image, isNotNull);
  });
}
