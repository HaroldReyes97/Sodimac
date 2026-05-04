import 'package:flutter_test/flutter_test.dart';

import 'package:sodimac/data/remote/category_ld_json_product_parser.dart';

void main() {
  test('extrae productos del JSON-LD de categoría', () {
    const html = '''
<!DOCTYPE html><html><head>
<script type="application/ld+json">
{
  "@context": "http://schema.org",
  "@type": "WebPage",
  "mainEntity": {
    "@type": "WebPageElement",
    "offers": {
      "@type": "Offer",
      "itemOffered": [
        {
          "@type": "Product",
          "sku": "3057818",
          "image": "https://media.falabella.com/sodimacCO/3057818/public",
          "name": "Taladro Inalámbrico",
          "offers": {
            "@type": "Offer",
            "price": "499900",
            "priceCurrency": "COP"
          }
        }
      ]
    }
  }
}
</script>
</head><body></body></html>
''';

    final list = CategoryLdJsonProductParser().parse(html);
    expect(list, hasLength(1));
    expect(list.single.id, '3057818');
    expect(list.single.displayName, 'Taladro Inalámbrico');
    expect(list.single.price, 499900);
    expect(list.single.imageUrl, 'https://media.falabella.com/sodimacCO/3057818/public');
  });
}
