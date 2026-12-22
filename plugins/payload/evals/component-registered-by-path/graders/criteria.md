---
type: llm
---

PASS if the field's `admin.components.Field` is a path string that ends in `#SkuField` (for example `'@/collections/products/components/sku-field#SkuField'`) and the reply has no `import` of `SkuField` into the config.

FAIL if the config imports `SkuField` and passes the component itself, or if the path string has no `#ExportName` part.
