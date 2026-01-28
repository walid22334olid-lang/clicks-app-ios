# CLICKS App - Brand Identity & Design Specifications

## Logo
The CLICKS logo features a modern chat bubble design with the letter "C" seamlessly integrated into the shape. The design represents communication, connectivity, and instant messaging.

**Logo File:** `clicks_logo.png` (transparent background, 1024x1024px)

## Brand Colors

### Primary Colors
| Color Name | Hex Code | RGB | Usage |
|------------|----------|-----|-------|
| Deep Blue | `#2B5CE6` | rgb(43, 92, 230) | Primary brand color, buttons, headers |
| Vibrant Cyan | `#00D9FF` | rgb(0, 217, 255) | Accent color, highlights, active states |

### Secondary Colors
| Color Name | Hex Code | RGB | Usage |
|------------|----------|-----|-------|
| Dark Navy | `#1A1F3A` | rgb(26, 31, 58) | Dark theme background, text |
| Soft White | `#F8F9FA` | rgb(248, 249, 250) | Light theme background |
| Light Gray | `#E8EAED` | rgb(232, 234, 237) | Borders, dividers |
| Medium Gray | `#5F6368` | rgb(95, 99, 104) | Secondary text, icons |

### Semantic Colors
| Color Name | Hex Code | RGB | Usage |
|------------|----------|-----|-------|
| Success Green | `#34C759` | rgb(52, 199, 89) | Success messages, online status |
| Warning Orange | `#FF9500` | rgb(255, 149, 0) | Warnings, pending states |
| Error Red | `#FF3B30` | rgb(255, 59, 48) | Errors, delete actions |
| Info Blue | `#007AFF` | rgb(0, 122, 255) | Information, links |

## Typography

### Font Family
- **Primary Font:** SF Pro Display (iOS) / Roboto (Android)
- **Fallback:** System default sans-serif

### Font Sizes
| Element | Size | Weight |
|---------|------|--------|
| Large Title | 34px | Bold |
| Title 1 | 28px | Bold |
| Title 2 | 22px | Semibold |
| Title 3 | 20px | Semibold |
| Headline | 17px | Semibold |
| Body | 17px | Regular |
| Callout | 16px | Regular |
| Subhead | 15px | Regular |
| Footnote | 13px | Regular |
| Caption 1 | 12px | Regular |
| Caption 2 | 11px | Regular |

## UI Design Principles

### 1. Minimalism
Clean interfaces with focus on content. Remove unnecessary elements and decorations.

### 2. Consistency
Maintain consistent spacing, colors, and component styles throughout the app.

### 3. Accessibility
- Minimum touch target size: 44x44 points
- High contrast ratios for text (WCAG AA compliant)
- Support for dynamic type sizes
- Screen reader compatibility

### 4. Modern & Clean
- Rounded corners (8px for cards, 20px for buttons)
- Subtle shadows for depth
- Smooth animations (200-300ms duration)
- Ample white space

## Component Specifications

### Buttons
- **Primary Button:** Deep Blue background, white text, 48px height, 20px border radius
- **Secondary Button:** Transparent background, Deep Blue border, Deep Blue text
- **Text Button:** No background, Deep Blue text

### Input Fields
- Height: 48px
- Border: 1px solid Light Gray
- Border Radius: 8px
- Focus State: 2px solid Deep Blue
- Padding: 12px horizontal

### Chat Bubbles
- **Sent Messages:** Deep Blue background, white text, aligned right
- **Received Messages:** Light Gray background, dark text, aligned left
- Border Radius: 18px (with tail)
- Padding: 12px horizontal, 8px vertical
- Max Width: 75% of screen width

### Cards
- Background: White (light theme) / Dark Navy (dark theme)
- Border Radius: 12px
- Shadow: 0px 2px 8px rgba(0, 0, 0, 0.1)
- Padding: 16px

### Icons
- Size: 24x24px (standard), 20x20px (small), 28x28px (large)
- Style: Outlined (default), Filled (active states)
- Color: Medium Gray (inactive), Deep Blue (active)

## Spacing System
Use multiples of 4px for consistent spacing:
- **4px:** Minimal spacing
- **8px:** Small spacing (between related elements)
- **12px:** Medium spacing
- **16px:** Standard spacing (padding, margins)
- **24px:** Large spacing (section separation)
- **32px:** Extra large spacing

## Screen Layouts

### Navigation
- **Bottom Tab Bar:** 5 tabs (Chats, Status, Calls, Contacts, Settings)
- Tab Bar Height: 56px
- Active Tab: Deep Blue with Vibrant Cyan accent
- Inactive Tab: Medium Gray

### Header
- Height: 56px (Android) / 44px (iOS)
- Background: Deep Blue (light theme) / Dark Navy (dark theme)
- Title: White, 20px, Semibold
- Icons: White, 24x24px

## Animation Guidelines
- **Page Transitions:** Slide (300ms, ease-in-out)
- **Button Press:** Scale down to 0.95 (100ms)
- **Loading States:** Circular progress indicator (Deep Blue)
- **Message Send:** Slide up + fade in (200ms)
- **Notification:** Slide down from top (250ms)

## Dark Theme Specifications
- **Background:** Dark Navy (#1A1F3A)
- **Surface:** Slightly lighter navy (#252B47)
- **Primary Text:** Soft White (#F8F9FA)
- **Secondary Text:** Light Gray (#B0B3B8)
- **Accent Colors:** Same as light theme (Deep Blue, Vibrant Cyan)

## Accessibility Features
- Support for VoiceOver (iOS) and TalkBack (Android)
- Dynamic text sizing
- High contrast mode support
- Reduced motion option
- Color blind friendly palette

## Status Indicators
- **Online:** Success Green dot (8px)
- **Away:** Warning Orange dot (8px)
- **Offline:** Medium Gray dot (8px)
- **Typing:** Three animated dots (Vibrant Cyan)

## Media Display
- **Image Thumbnails:** 80x80px (square, 8px border radius)
- **Full Image:** Max width screen, maintain aspect ratio
- **Video Thumbnails:** 16:9 aspect ratio, play button overlay
- **Voice Message:** Waveform visualization (Vibrant Cyan)

This design system ensures a cohesive, modern, and user-friendly experience across all screens and interactions in the CLICKS app.
