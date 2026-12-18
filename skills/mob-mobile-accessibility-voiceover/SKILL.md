---
name: mob-mobile-accessibility-voiceover
description: >-
  Use when: Auditing a mobile app against WCAG 2.1/2.2 AA and Apple/Google accessibility guidelines. Audits and remediates mobile apps for iOS VoiceOver, Android TalkBack, Dynamic Type/font scaling, color contrast, and touch-target accessibility compliance. Produces: Accessibility audit report covering labels, contrast, touch targets, and focus order. | Kích hoạt khi cần: Kiểm toán Accessibility Mobile cho VoiceOver, TalkBack và Dynamic Type - Kiểm tra và khắc phục lỗi accessibility trên ứng dụng di động cho iOS VoiceOver, Android TalkBack, phóng chữ Dynamic Type, độ tương phản màu và kích thước vùng chạm..
---

# Mobile Accessibility Audits for VoiceOver, TalkBack, and Dynamic Type (Kiểm toán Accessibility Mobile cho VoiceOver, TalkBack và Dynamic Type)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-mobile-accessibility-voiceover`
> **VI Summary:** Kiểm tra và khắc phục lỗi accessibility trên ứng dụng di động cho iOS VoiceOver, Android TalkBack, phóng chữ Dynamic Type, độ tương phản màu và kích thước vùng chạm.

## 1. When to Use / Khi nào kích hoạt
- Auditing a mobile app against WCAG 2.1/2.2 AA and Apple/Google accessibility guidelines.
- Fixing unlabelled icon buttons, broken swipe order, or clipped text at 200% font scale.
- Implementing custom accessibility actions, live regions, and focus management for modals.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Every interactive element must expose a concise, localized label, role, and current state without redundant type words.
- Group related card metadata into single accessible containers so screen readers do not require excessive swipes.
- Support Dynamic Type / system font scaling up to at least 200% without text truncation or overlapping controls.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Platform & Framework** | iOS UIKit/SwiftUI, Android Views/Compose, React Native, or Flutter. |
| **Compliance Target** | WCAG 2.1/2.2 AA, ADA/EAA deadlines, or internal accessibility rubric. |
| **Critical User Flows** | Onboarding, auth, search, forms, checkout, and media controls. |
| **Assistive Tech Scope** | VoiceOver, TalkBack, Switch Control, Dynamic Type, and Reduce Motion. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Run Automated Accessibility Scanners
  - Inspect screens using Xcode Accessibility Inspector, Android Accessibility Scanner, and lint checks.
  - Flag missing labels, insufficient contrast (< 4.5:1 normal text, < 3:1 large text), and small touch targets.

### Step 2: Fix Labels, Roles, States, and Grouping
  - Add accessibilityLabel/contentDescription to icon-only buttons and mark decorative images hidden.
  - Set proper semantic roles (button, header, tab, switch) and state values (selected, checked, disabled).

### Step 3: Enforce Dynamic Type and Flexible Layouts
  - Replace fixed pixel heights on text containers with minHeight and vertical wrap/scroll support.
  - Test all critical screens at XXL / 200% system font size to ensure zero clipped buttons or overlapping labels.

### Step 4: Manage Focus Order, Live Regions, and Motion
  - Move screen-reader focus to newly opened dialogs/errors and restore focus on dismissal.
  - Announce async status updates via live regions and respect Reduce Motion / animator duration scale.

### Step 5: Perform Real Screen-Reader Walkthroughs
  - Navigate end-to-end flows eyes-free on physical devices with VoiceOver (iOS) and TalkBack (Android).
  - Verify custom sliders, date pickers, and swipe-to-delete actions have accessible alternatives.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Minimum touch target size: 44x44 pt on iOS, 48x48 dp on Android (WCAG 2.2 minimum 24x24 CSS px).
- Color contrast: >= 4.5:1 for normal text, >= 3.0:1 for large text (>= 18pt / 14pt bold) and UI icons.
- Do not include the word 'button' in accessibilityLabel; the OS announces the role automatically.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Using numberOfLines = 1 on buttons or headers, causing essential labels to truncate to '...' at large font sizes.
- [!] Leaving background screen elements focusable by VoiceOver/TalkBack behind a custom modal overlay.
- [!] Relying solely on color (red/green) to convey form validation errors or status badges.

### Verification Checklist
- [ ] Accessibility audit report covering labels, contrast, touch targets, and focus order.
- [ ] Remediated semantic roles, grouped list cards, and modal focus trapping.
- [ ] Verified 200% Dynamic Type / font-scale layout pass with zero truncation.
- [ ] Sign-off from physical VoiceOver and TalkBack end-to-end walkthroughs.
