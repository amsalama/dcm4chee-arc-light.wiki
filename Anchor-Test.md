# Anchor Test

## Special OS markdown headers

- [Requirements](#requirements)

## normal MD headers, with gollum 4 markdown style

- `[[Heading|Anchor Test#heading]]`: [[Heading|Anchor Test#heading]]
- `[[Subheading|Anchor Test#subheading]]`: [[Subheading|Anchor Test#subheading]]
- `[[Subheading|Anchor Test#heading_subheading]]`: [[Subheading|Anchor Test#heading_subheading]]

.. with corrected page names to exact (gollum 5.X seems to require that)
- `[[Heading|Anchor-Test#heading]]`: [[Heading|Anchor-Test#heading]]
- `[[Subheading|Anchor-Test#subheading]]`: [[Subheading|Anchor-Test#subheading]]
- `[[Subheading|Anchor-Test#heading_subheading]]`: [[Subheading|Anchor-Test#heading_subheading]]

## normal MD headers

- `[Heading](#heading)`: [Heading](#heading)
- `[Subheading](#subheading)`: [Subheading](#subheading)
- `[[Heading|#heading]]`: [[Heading|#heading]]
- `[[Subheading|#subheading]]`: [[Subheading|#subheading]]

## dummy content before headings

a


a


a


a


a


a


a


a


a


a


a
# Heading

## Subheading

Requirements
------------
.. OS style header