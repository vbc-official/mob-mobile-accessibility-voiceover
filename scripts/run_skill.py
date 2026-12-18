#!/usr/bin/env python3
"""Python runner and input validator for mob-mobile-accessibility-voiceover."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "094",
  "slug": "mob-mobile-accessibility-voiceover",
  "title": "Mobile Accessibility Audits for VoiceOver, TalkBack, and Dynamic Type",
  "description": "Audits and remediates mobile apps for iOS VoiceOver, Android TalkBack, Dynamic Type/font scaling, color contrast, and touch-target accessibility compliance.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Platform & Framework",
      "detail": "iOS UIKit/SwiftUI, Android Views/Compose, React Native, or Flutter."
    },
    {
      "field": "Compliance Target",
      "detail": "WCAG 2.1/2.2 AA, ADA/EAA deadlines, or internal accessibility rubric."
    },
    {
      "field": "Critical User Flows",
      "detail": "Onboarding, auth, search, forms, checkout, and media controls."
    },
    {
      "field": "Assistive Tech Scope",
      "detail": "VoiceOver, TalkBack, Switch Control, Dynamic Type, and Reduce Motion."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Run Automated Accessibility Scanners",
      "actions": [
        "Inspect screens using Xcode Accessibility Inspector, Android Accessibility Scanner, and lint checks.",
        "Flag missing labels, insufficient contrast (< 4.5:1 normal text, < 3:1 large text), and small touch targets."
      ]
    },
    {
      "stepTitle": "Fix Labels, Roles, States, and Grouping",
      "actions": [
        "Add accessibilityLabel/contentDescription to icon-only buttons and mark decorative images hidden.",
        "Set proper semantic roles (button, header, tab, switch) and state values (selected, checked, disabled)."
      ]
    },
    {
      "stepTitle": "Enforce Dynamic Type and Flexible Layouts",
      "actions": [
        "Replace fixed pixel heights on text containers with minHeight and vertical wrap/scroll support.",
        "Test all critical screens at XXL / 200% system font size to ensure zero clipped buttons or overlapping labels."
      ]
    },
    {
      "stepTitle": "Manage Focus Order, Live Regions, and Motion",
      "actions": [
        "Move screen-reader focus to newly opened dialogs/errors and restore focus on dismissal.",
        "Announce async status updates via live regions and respect Reduce Motion / animator duration scale."
      ]
    },
    {
      "stepTitle": "Perform Real Screen-Reader Walkthroughs",
      "actions": [
        "Navigate end-to-end flows eyes-free on physical devices with VoiceOver (iOS) and TalkBack (Android).",
        "Verify custom sliders, date pickers, and swipe-to-delete actions have accessible alternatives."
      ]
    }
  ],
  "rules": [
    "Minimum touch target size: 44x44 pt on iOS, 48x48 dp on Android (WCAG 2.2 minimum 24x24 CSS px).",
    "Color contrast: >= 4.5:1 for normal text, >= 3.0:1 for large text (>= 18pt / 14pt bold) and UI icons.",
    "Do not include the word 'button' in accessibilityLabel; the OS announces the role automatically."
  ],
  "pitfalls": [
    "Using numberOfLines = 1 on buttons or headers, causing essential labels to truncate to '...' at large font sizes.",
    "Leaving background screen elements focusable by VoiceOver/TalkBack behind a custom modal overlay.",
    "Relying solely on color (red/green) to convey form validation errors or status badges."
  ],
  "checklist": [
    "Accessibility audit report covering labels, contrast, touch targets, and focus order.",
    "Remediated semantic roles, grouped list cards, and modal focus trapping.",
    "Verified 200% Dynamic Type / font-scale layout pass with zero truncation.",
    "Sign-off from physical VoiceOver and TalkBack end-to-end walkthroughs."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
