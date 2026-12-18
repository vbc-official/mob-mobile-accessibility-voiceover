#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="094"
SKILL_SLUG="mob-mobile-accessibility-voiceover"
REPO_URL="https://github.com/vbc-official/mob-mobile-accessibility-voiceover.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Platform & Framework" "iOS UIKit/SwiftUI, Android Views/Compose, React Native, or Flutter."
  printf '  - %s: %s\n' "Compliance Target" "WCAG 2.1/2.2 AA, ADA/EAA deadlines, or internal accessibility rubric."
  printf '  - %s: %s\n' "Critical User Flows" "Onboarding, auth, search, forms, checkout, and media controls."
  printf '  - %s: %s\n' "Assistive Tech Scope" "VoiceOver, TalkBack, Switch Control, Dynamic Type, and Reduce Motion."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Accessibility audit report covering labels, contrast, touch targets, and focus order."
  printf '%s\n' "2. [ ] Remediated semantic roles, grouped list cards, and modal focus trapping."
  printf '%s\n' "3. [ ] Verified 200% Dynamic Type / font-scale layout pass with zero truncation."
  printf '%s\n' "4. [ ] Sign-off from physical VoiceOver and TalkBack end-to-end walkthroughs."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Run Automated Accessibility Scanners"
  printf '   - %s\n' "Inspect screens using Xcode Accessibility Inspector, Android Accessibility Scanner, and lint checks."
  printf '   - %s\n' "Flag missing labels, insufficient contrast (< 4.5:1 normal text, < 3:1 large text), and small touch targets."
  printf '%s\n' "2. Fix Labels, Roles, States, and Grouping"
  printf '   - %s\n' "Add accessibilityLabel/contentDescription to icon-only buttons and mark decorative images hidden."
  printf '   - %s\n' "Set proper semantic roles (button, header, tab, switch) and state values (selected, checked, disabled)."
  printf '%s\n' "3. Enforce Dynamic Type and Flexible Layouts"
  printf '   - %s\n' "Replace fixed pixel heights on text containers with minHeight and vertical wrap/scroll support."
  printf '   - %s\n' "Test all critical screens at XXL / 200% system font size to ensure zero clipped buttons or overlapping labels."
  printf '%s\n' "4. Manage Focus Order, Live Regions, and Motion"
  printf '   - %s\n' "Move screen-reader focus to newly opened dialogs/errors and restore focus on dismissal."
  printf '   - %s\n' "Announce async status updates via live regions and respect Reduce Motion / animator duration scale."
  printf '%s\n' "5. Perform Real Screen-Reader Walkthroughs"
  printf '   - %s\n' "Navigate end-to-end flows eyes-free on physical devices with VoiceOver (iOS) and TalkBack (Android)."
  printf '   - %s\n' "Verify custom sliders, date pickers, and swipe-to-delete actions have accessible alternatives."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Minimum touch target size: 44x44 pt on iOS, 48x48 dp on Android (WCAG 2.2 minimum 24x24 CSS px)."
  printf '  * %s\n' "Color contrast: >= 4.5:1 for normal text, >= 3.0:1 for large text (>= 18pt / 14pt bold) and UI icons."
  printf '  * %s\n' "Do not include the word 'button' in accessibilityLabel; the OS announces the role automatically."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
