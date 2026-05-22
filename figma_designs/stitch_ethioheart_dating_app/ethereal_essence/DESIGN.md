---
name: Ethereal Essence
colors:
  surface: '#fcf9f8'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e5e2e1'
  on-surface: '#1c1b1b'
  on-surface-variant: '#5a4042'
  inverse-surface: '#313030'
  inverse-on-surface: '#f3f0ef'
  outline: '#8e6f71'
  outline-variant: '#e2bec0'
  surface-tint: '#ba1340'
  primary: '#b60e3d'
  on-primary: '#ffffff'
  primary-container: '#da3054'
  on-primary-container: '#fffbff'
  inverse-primary: '#ffb2b8'
  secondary: '#9b4053'
  on-secondary: '#ffffff'
  secondary-container: '#ff8fa3'
  on-secondary-container: '#792539'
  tertiary: '#6a575d'
  on-tertiary: '#ffffff'
  tertiary-container: '#846f75'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdadb'
  primary-fixed-dim: '#ffb2b8'
  on-primary-fixed: '#40000f'
  on-primary-fixed-variant: '#91002d'
  secondary-fixed: '#ffd9dd'
  secondary-fixed-dim: '#ffb2bd'
  on-secondary-fixed: '#400014'
  on-secondary-fixed-variant: '#7d283c'
  tertiary-fixed: '#f6dce3'
  tertiary-fixed-dim: '#d9c0c7'
  on-tertiary-fixed: '#25181d'
  on-tertiary-fixed-variant: '#534248'
  background: '#fcf9f8'
  on-background: '#1c1b1b'
  surface-variant: '#e5e2e1'
typography:
  display-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 40px
    fontWeight: '800'
    lineHeight: '1.1'
    letterSpacing: -0.03em
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 28px
    fontWeight: '700'
    lineHeight: '1.2'
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Bricolage Grotesque
    fontSize: 24px
    fontWeight: '700'
    lineHeight: '1.2'
  body-md:
    fontFamily: Hanken Grotesk
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.6'
  body-sm:
    fontFamily: Hanken Grotesk
    fontSize: 14px
    fontWeight: '400'
    lineHeight: '1.5'
  label-bold:
    fontFamily: Hanken Grotesk
    fontSize: 12px
    fontWeight: '700'
    lineHeight: '1'
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  container-margin: 20px
  gutter: 16px
  stack-sm: 8px
  stack-md: 24px
  stack-lg: 48px
---

## Brand & Style

This design system establishes a premium, personality-first dating experience tailored for the Ethiopian market, emphasizing depth and intentionality. The visual language shifts from dark and moody to an airy, **Ethereal Minimalism**. It evokes a sense of freshness, optimism, and soft romanticism while maintaining a high-end, sophisticated feel.

The aesthetic prioritizes whitespace and soft, luminous transitions. By blending minimalist structures with hints of organic, diffused color, the UI feels like a breathable space for connection. The goal is to move away from the "gamified" feel of traditional dating apps and toward a "sanctuary" feel that celebrates individual identity.

## Colors

The palette is anchored by an almost-white, neutral base that feels expansive. To create the "ethereal" effect, surfaces are layered with extremely low-opacity pink and red gradients, acting as a soft atmospheric glow rather than a solid color.

- **Primary Accent:** A sophisticated soft red-to-pink gradient used for primary actions and status indicators.
- **Surface:** The background is not a flat white but a warm `#FAFAFA` to reduce eye strain and feel more organic.
- **Typography:** High-contrast dark neutrals ensure absolute readability against the light, luminous backgrounds.
- **Status & Traits:** Secondary colors remain vibrant but are softened with increased white values to match the light theme.

## Typography

The typography strategy balances character with clarity. **Bricolage Grotesque** provides a quirky, personality-driven feel for headlines, reflecting the unique "loveprint" of each user. Its tight tracking and bold weights create a modern, editorial look.

**Hanken Grotesk** is used for all functional text. It is a clean, contemporary sans-serif that offers excellent legibility at small sizes, crucial for reading long-form compatibility descriptions. For light mode, we avoid pure black typography, opting for a very deep charcoal (`#1A1A1A`) to maintain a premium feel.

## Layout & Spacing

This design system uses a **Fluid Content Model** with generous safe margins to enhance the feeling of "airiness." 

- **Grid:** A 12-column system is used for desktop, but for the primary mobile experience, we rely on a single-column stack with nested horizontal scrolling for "chips" and "traits."
- **Rhythm:** We use a base-8 spacing scale. However, for primary sections, we utilize "breathing room"—empty space that is 1.5x the standard margin—to separate distinct thoughts or profile sections.
- **Mobile Adaptivity:** On mobile, margins are locked to 20px. Content cards use a full-width approach with internal padding of 24px to keep the focus on the text and imagery.

## Elevation & Depth

To maintain the ethereal vibe, we move away from heavy, dark shadows. Instead, we use:

- **Luminous Layers:** Depth is created by stacking pure white cards (`#FFFFFF`) on top of the almost-white background (`#FAFAFA`).
- **Ambient Glows:** Instead of drop shadows, we use very soft, wide-spread blurs with a hint of the primary color (e.g., `0px 20px 40px rgba(255, 77, 109, 0.04)`).
- **Glassmorphism:** Navigation bars and sticky headers use a 20px backdrop blur with a 60% translucent white fill. This allows the background "glows" to peek through as the user scrolls.

## Shapes

The shape language is "Softly Geometric." We avoid the clinical feel of sharp corners and the overly playful feel of full pill shapes for containers.

- **Primary Cards:** Use the `rounded-lg` (1rem) setting to feel substantial yet approachable.
- **Interactive Elements:** Buttons and input fields use the base `rounded` (0.5rem) setting.
- **Personality Chips:** Smaller tags (like "AIPO" or "RWEO") use a pill-shape to distinguish them from structural elements.
- **Imagery:** Profile photos should have a subtle 0.5rem radius to align with the UI components.

## Components

- **Buttons:** Primary buttons use the soft red-to-pink gradient with white text. Secondary buttons are "Ghost" style—a 1px soft pink border with dark text.
- **Compatibility Cards:** These are the centerpiece. Use a pure white background, 1rem rounded corners, and a very light, wide ambient pink glow. Headlines within cards should be dark and bold.
- **Trait Chips:** Small, rounded containers with a low-saturation background color and dark text (e.g., a very pale mint for "Active").
- **Dating DNA Sliders:** Custom sliders using a thin 2px neutral line and a bold, circular "handle" that mimics the primary gradient.
- **Interaction Feedback:** When a user selects an option (like "Strongly Agree"), the circle should fill with the soft red gradient and a white "sparkle" icon.
- **Profile Headers:** Large, immersive photography with a subtle gradient overlay at the bottom to ensure the dark typography of the name and stats remains legible.