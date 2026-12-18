# wordpress

Operates a live WordPress site through the logged-in wp-admin browser. It is for sites with no SSH, WP-CLI or application password, where every change is a write to production.

```bash
/plugin install wordpress@tutods
```

Needs the Orca browser CLI, with your wp-admin session logged in. It uses the site's Elementor MCP when one is configured.

## Skill

| Skill | Use it when |
| --- | --- |
| `wp-live-site` | Planning, describing or making any change or check on a live WordPress site, a steps-only answer included, and when asked to use SSH or WP-CLI on one. Not for plugin or theme source code |

It covers page builders (Elementor, Crocoblock and JetEngine), snippet and SEO plugins, cache, posts and products, and the site's Instagram and Facebook.

## Agent

| Agent | Job |
| --- | --- |
| `wp-site` | Executes one scoped change or check on the live site: page builder edits, Crocoblock data, snippets, SEO settings and visual validation. Plugin or theme source code goes to a general agent |

## Every write is a live write

![The agent opens its own tab, backs up what it will change, writes through wp-admin or the Elementor MCP, and verifies on the live site](../../docs/diagrams/live-write.svg)

The agent works in its own browser tab and never closes one, since another agent may own the active tab.

## Checking a change

```bash
claude plugin validate ./plugins/wordpress --strict
claude plugin eval ./plugins/wordpress --trust-plugin --no-publish --threshold 0.8 --model sonnet --judge-model haiku
```
